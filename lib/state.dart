import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data_packs.dart';
import 'game.dart';
import 'models.dart';
import 'stats.dart';
import 'weather.dart';

const MethodChannel _native = MethodChannel('glowcheck/native');

String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// Uygulamanın tek durum nesnesi. Android widget'ı ve bildirimler de aynı
// SharedPreferences dosyasına "rdone_<tarih>_<rutinId>" anahtarıyla yazar.
class AppState extends ChangeNotifier {
  late SharedPreferences _p;
  SharedPreferences get prefs => _p; // istatistik / takvim okumaları için
  bool weeklyInsight = true; // Pazar akşamı "haftalık analiz" bildirimi

  String userName = '';
  String track = ''; // boşsa henüz seçilmemiş
  ThemeMode themeMode = ThemeMode.system;
  String cityName = cities[0].name;
  bool notif = true;
  bool ongoing = true; // bildirim ekraninda kalici "siradaki rutin" bildirimi
  int xp = 0;
  int totalDone = 0;
  int bestStreak = 0;
  bool perfectEver = false;
  final Set<String> _awarded = {};
  bool useLocation = true; // hava durumu için konumumu kullan
  bool _usedLocation = false;
  List<Routine> custom = [];

  WeatherData? weather;
  bool weatherFailed = false;
  DateTime? _weatherAt;

  bool get onboarded => userName.isNotEmpty && track.isNotEmpty;

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    userName = _p.getString('name') ?? '';
    track = _p.getString('track') ?? '';
    cityName = _p.getString('city') ?? cities[0].name;
    notif = _p.getBool('notif') ?? true;
    ongoing = _p.getBool('ongoing') ?? true;
    weeklyInsight = _p.getBool('weekly_insight') ?? true;
    xp = _p.getInt('xp_total') ?? 0;
    totalDone = _p.getInt('total_done') ?? 0;
    bestStreak = _p.getInt('best_streak') ?? 0;
    perfectEver = _p.getBool('perfect_ever') ?? false;
    _awarded.addAll(_p.getStringList('xp_awarded') ?? const []);
    useLocation = _p.getBool('use_location') ?? true;
    themeMode = switch (_p.getString('theme')) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final packs = _p.getStringList('installed_packs');
    installedPacks = packs == null ? {...defaultPacks} : packs.toSet();
    _loadCustom();
    _cleanOld();
    // İlk çalıştırma: var olan onaylar XP vermez ("zaten ödüllendi" say)
    if (!_p.containsKey('xp_seeded')) {
      for (final k in _p.getKeys()) {
        final m = RegExp(r'^rdone_(.+)$').firstMatch(k);
        if (m != null && _p.getBool(k) == true) _awarded.add(m.group(1)!);
      }
      _p.setBool('xp_seeded', true);
      _p.setStringList('xp_awarded', _awarded.toList());
    }
    _loadDone();
    updateInsight();
    _pushNative();
  }

  // ---------------------------------------------------------- rutinler

  // Hazır paketlerdeki tüm rutinler (kullanıcı bunları düzenleyebilir / silebilir)
  List<Routine> get _builtins => allPackRoutines;
  Routine? _builtinById(String id) {
    for (final r in _builtins) {
      if (r.id == id) return r;
    }
    return null;
  }

  bool isSuggested(Routine r) => _builtinById(r.id) != null;

  // Kurulu hazır paketler (Rutin Kütüphanesi'nden eklenir / kaldırılır)
  Set<String> installedPacks = {...defaultPacks};
  bool isInstalled(String packId) => installedPacks.contains(packId);
  bool _packOn(Routine b) => installedPacks.contains(routinePack[b.id]);

  void setPacks(String forTrack, Set<String> ids) {
    installedPacks
      ..removeWhere((p) => packById(p)?.track == forTrack)
      ..addAll(ids);
    _savePacks();
  }

  void installPack(String id) {
    installedPacks.add(id);
    // Daha önce silinmiş rutinleri yeniden görünür yap
    for (final r in packById(id)?.routines ?? const <Routine>[]) {
      hidden.remove(r.id);
    }
    _p.setStringList('hidden_routines', hidden.toList());
    _savePacks();
  }

  void uninstallPack(String id) {
    installedPacks.remove(id);
    _savePacks();
  }

  void _savePacks() {
    _p.setStringList('installed_packs', installedPacks.toList());
    _loadDone();
    notifyListeners();
    _pushNative();
  }

  // Etkin rutinler: kurulu paketlerdeki önerilenler (silinenler hariç, düzenlenenler
  // kullanıcının haliyle) + kullanıcının eklediği rutinler
  List<Routine> _effective(String? forTrack) {
    final byId = {for (final c in custom) c.id: c};
    return [
      for (final b in _builtins)
        if ((forTrack == null || b.track == forTrack) && _packOn(b) && !hidden.contains(b.id)) byId[b.id] ?? b,
      for (final c in custom)
        if ((forTrack == null || c.track == forTrack) && _builtinById(c.id) == null) c,
    ];
  }

  List<Routine> get allRoutines => _effective(null);

  List<Routine> get routines {
    final list = _effective(track.isEmpty ? 'makeup' : track);
    list.sort((a, b) => _minutes(a).compareTo(_minutes(b)));
    return list;
  }

  // Bu türde silinmiş ya da değiştirilmiş önerilen rutin var mı?
  bool get canRestoreDefaults => _builtins.any(
        (b) => b.track == track && _packOn(b) && (hidden.contains(b.id) || custom.any((c) => c.id == b.id)),
      );

  int _minutes(Routine r) {
    final t = timeOf(r);
    return t.hour * 60 + t.minute;
  }

  TimeOfDay timeOf(Routine r) {
    final s = _p.getString('time_${r.id}');
    if (s != null) {
      final parts = s.split(':');
      if (parts.length == 2) {
        return TimeOfDay(hour: int.tryParse(parts[0]) ?? r.hour, minute: int.tryParse(parts[1]) ?? r.minute);
      }
    }
    return TimeOfDay(hour: r.hour, minute: r.minute);
  }

  String timeText(Routine r) {
    final t = timeOf(r);
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  // Zamanı gelmiş ve yapılmamış en yakın rutin, yoksa sıradaki, hepsi bittiyse null
  Routine? get currentRoutine {
    final now = TimeOfDay.now();
    final nowMin = now.hour * 60 + now.minute;
    final pending = routines.where((r) => !r.isDone).toList();
    final due = pending.where((r) => _minutes(r) <= nowMin).toList();
    if (due.isNotEmpty) return due.last;
    return pending.isEmpty ? null : pending.first;
  }

  bool isDue(Routine r) {
    final now = TimeOfDay.now();
    return _minutes(r) <= now.hour * 60 + now.minute;
  }

  int get totalToday => routines.length;
  int get doneToday => routines.where((r) => r.isDone).length;

  // ---------------------------------------------------------- tamamlama

  void _loadDone() {
    final day = ymd(DateTime.now());
    for (final r in allRoutines) {
      final full = _p.getBool('rdone_${day}_${r.id}') ?? false;
      final partial = (_p.getString('sdone_${day}_${r.id}') ?? '')
          .split(',')
          .where((e) => e.isNotEmpty)
          .map(int.parse)
          .toSet();
      for (var i = 0; i < r.steps.length; i++) {
        r.steps[i].done = full || partial.contains(i);
      }
    }
  }

  void _saveDone(Routine r) {
    final day = ymd(DateTime.now());
    if (r.isDone) {
      _p.setBool('rdone_${day}_${r.id}', true);
      _p.remove('sdone_${day}_${r.id}');
    } else {
      _p.remove('rdone_${day}_${r.id}');
      final idx = [for (var i = 0; i < r.steps.length; i++) if (r.steps[i].done) i];
      if (idx.isEmpty) {
        _p.remove('sdone_${day}_${r.id}');
      } else {
        _p.setString('sdone_${day}_${r.id}', idx.join(','));
      }
    }
    notifyListeners();
    _nativeRefresh();
  }

  // Adım adım işaretleme; son adım tamamlanınca rutin onaylanmış sayılır (XP).
  int toggleStep(Routine r, int i) {
    r.steps[i].done = !r.steps[i].done;
    final key = '${ymd(DateTime.now())}_${r.id}';
    final gained = r.isDone ? (_award(key) ? kXpPerRoutine : 0) : (_revoke(key) ? 0 : 0);
    _saveDone(r);
    _updateMilestones();
    _saveGame();
    return gained;
  }

  // Tek dokunuşla tüm rutini onayla / geri al
  // Kazanılan XP'yi döndürür (geri almada 0).
  int setRoutineDone(Routine r, bool done) {
    for (final s in r.steps) {
      s.done = done;
    }
    final key = '${ymd(DateTime.now())}_${r.id}';
    final gained = done ? (_award(key) ? kXpPerRoutine : 0) : (_revoke(key) ? 0 : 0);
    _saveDone(r);
    _updateMilestones();
    _saveGame();
    return gained;
  }

  void resetToday() {
    for (final r in allRoutines) {
      setRoutineDone(r, false);
    }
  }

  // ---------------------------------------------------------- takip

  bool doneOn(Routine r, DateTime d) {
    if (ymd(d) == ymd(DateTime.now())) return r.isDone;
    return _p.getBool('rdone_${ymd(d)}_${r.id}') ?? false;
  }

  int doneCountOn(DateTime d) => routines.where((r) => doneOn(r, d)).length;

  // Son 7 gün (eskiden yeniye)
  List<DateTime> get lastDays {
    final today = DateTime.now();
    return [for (var i = 6; i >= 0; i--) DateTime(today.year, today.month, today.day - i)];
  }

  // Art arda gün serisi: o gün en az bir rutin yapıldıysa sayılır
  int get streak {
    if (routines.isEmpty) return 0;
    var d = DateTime.now();
    var count = 0;
    if (doneCountOn(d) == 0) d = DateTime(d.year, d.month, d.day - 1);
    while (doneCountOn(d) > 0 && count < 365) {
      count++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return count;
  }

  int get weekDoneTotal => lastDays.fold(0, (s, d) => s + doneCountOn(d));

  void _cleanOld() {
    final limit = ymd(DateTime.now().subtract(const Duration(days: 400)));
    for (final k in _p.getKeys().toList()) {
      final m = RegExp(r'^(rdone|sdone)_(\d{4}-\d{2}-\d{2})_').firstMatch(k);
      if (m != null && m.group(2)!.compareTo(limit) < 0) _p.remove(k);
    }
    _awarded.removeWhere((k) => k.substring(0, 10).compareTo(limit) < 0);
  }

  // ---------------------------------------------------------- ayarlar

  void setName(String v) {
    userName = v.trim();
    _p.setString('name', userName);
    notifyListeners();
  }

  void setTrack(String id) {
    track = id;
    _p.setString('track', id);
    notifyListeners();
    _pushNative();
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    _p.setString('theme', m == ThemeMode.light ? 'light' : m == ThemeMode.dark ? 'dark' : 'system');
    notifyListeners();
  }

  void setCity(String name) {
    cityName = name;
    _p.setString('city', name);
    weather = null;
    notifyListeners();
    refreshWeather(force: true);
  }

  Future<bool> setNotif(bool v) async {
    notif = v;
    _p.setBool('notif', v);
    notifyListeners();
    var ok = true;
    if (v) {
      try {
        ok = await _native.invokeMethod<bool>('requestNotifPermission') ?? true;
      } catch (_) {}
    }
    _nativeRefresh();
    return ok;
  }

  Future<bool> pinWidget({bool big = false}) async {
    try {
      return await _native.invokeMethod<bool>('pinWidget', {'big': big}) ?? false;
    } catch (_) {
      return false;
    }
  }

  void setTime(Routine r, TimeOfDay t) {
    final i = custom.indexWhere((c) => c.id == r.id);
    if (i >= 0) {
      custom[i] = _buildUser(r.id, custom[i].track, custom[i].name, t.hour, t.minute,
          custom[i].steps.map((s) => s.title).toList(), previous: custom[i]);
      _saveCustom();
    } else {
      _p.setString('time_${r.id}', '${t.hour}:${t.minute}');
    }
    notifyListeners();
    _pushNative();
  }

  // ---------------------------------------------------------- kullanıcı rutinleri
  // `custom` iki tür kayıt tutar:
  //  - kullanıcının eklediği rutinler (her türde: fitness / cilt / kişisel)
  //  - düzenlenmiş önerilen rutinler (önerilenle aynı id; önerilenin yerine geçer)
  // `hidden`: kullanıcının sildiği önerilen rutinlerin id'leri.
  Set<String> hidden = {};

  // Önerilen rutinden gelen adımın ayrıntılarını (nasıl yapılır, faydası...) korur
  RoutineStep _stepFor(Routine? base, String title, {bool done = false}) {
    for (final s in base?.steps ?? const <RoutineStep>[]) {
      if (s.title == title) {
        return RoutineStep(
          title: s.title,
          icon: s.icon,
          image: s.image,
          duration: s.duration,
          temp: s.temp,
          how: s.how,
          benefit: s.benefit,
          motivation: s.motivation,
          products: s.products,
          done: done,
        );
      }
    }
    return RoutineStep(title: title, done: done);
  }

  Routine _buildUser(String id, String trk, String name, int hour, int minute, List<String> steps,
      {Routine? previous}) {
    final base = _builtinById(id);
    final done = {for (final s in previous?.steps ?? const <RoutineStep>[]) s.title: s.done};
    return Routine(
      id: id,
      track: trk,
      name: name,
      subtitle: base?.subtitle ?? 'Kendi rutinim',
      intro: base?.intro ?? '',
      motivation: base?.motivation ?? 'Harikasın, bugünkü rutinini tamamladın! 🎉',
      icon: base?.icon ?? Icons.checklist,
      image: base?.image ?? '',
      hour: hour,
      minute: minute,
      steps: [for (final t in steps) _stepFor(base, t, done: done[t] ?? false)],
    );
  }

  // Yeni rutin: o an seçili türe eklenir
  void addCustom(String name, TimeOfDay time, List<String> steps) {
    final trk = track.isEmpty ? 'custom' : track;
    final r = _buildUser('user_${DateTime.now().millisecondsSinceEpoch}', trk, name, time.hour, time.minute, steps);
    custom.add(r);
    _saveCustom();
    notifyListeners();
    _pushNative();
  }

  // Herhangi bir rutini düzenle (önerilen rutin düzenlenince kullanıcı kopyası oluşur)
  void updateCustom(Routine r, String name, TimeOfDay time, List<String> steps) {
    final i = custom.indexWhere((c) => c.id == r.id);
    final updated = _buildUser(r.id, r.track, name, time.hour, time.minute, steps, previous: r);
    if (i >= 0) {
      custom[i] = updated;
    } else {
      custom.add(updated);
    }
    _p.remove('time_${r.id}'); // saat artık kayıtta
    _saveCustom();
    _saveDone(updated);
    _pushNative();
  }

  // Sil: önerilen rutin gizlenir (geri getirilebilir), eklenen rutin tamamen silinir
  void deleteCustom(Routine r) {
    custom.removeWhere((c) => c.id == r.id);
    if (_builtinById(r.id) != null) {
      hidden.add(r.id);
      _p.setStringList('hidden_routines', hidden.toList());
    }
    _saveCustom();
    notifyListeners();
    _pushNative();
  }

  // Seçili türdeki önerilen rutinleri ilk haline getir (kullanıcının eklediklerine dokunmaz)
  void restoreDefaults() {
    final ids = {for (final b in _builtins) if (b.track == track && _packOn(b)) b.id};
    hidden.removeAll(ids);
    custom.removeWhere((c) => ids.contains(c.id));
    for (final id in ids) {
      _p.remove('time_$id');
    }
    _p.setStringList('hidden_routines', hidden.toList());
    _saveCustom();
    _loadDone();
    notifyListeners();
    _pushNative();
  }

  void _saveCustom() {
    _p.setString(
      'custom_routines',
      jsonEncode([
        for (final r in custom)
          {
            'id': r.id,
            'track': r.track,
            'name': r.name,
            'hour': r.hour,
            'minute': r.minute,
            'steps': r.steps.map((s) => s.title).toList(),
          },
      ]),
    );
  }

  void _loadCustom() {
    hidden = (_p.getStringList('hidden_routines') ?? const []).toSet();
    final raw = _p.getString('custom_routines');
    if (raw == null) return;
    try {
      custom = [
        for (final o in jsonDecode(raw) as List)
          _buildUser(
            o['id'] as String,
            (o['track'] as String?) ?? 'custom', // eski kayıtlar: kişisel
            o['name'] as String,
            o['hour'] as int,
            o['minute'] as int,
            [for (final t in o['steps'] as List) t as String],
          ),
      ];
    } catch (_) {
      custom = [];
    }
  }

  // ---------------------------------------------------------- hava durumu

  City get city => cities.firstWhere((c) => c.name == cityName, orElse: () => cities[0]);

  String get placeLabel => _usedLocation ? 'Konumun' : cityName;

  void setUseLocation(bool v) {
    useLocation = v;
    _p.setBool('use_location', v);
    weather = null;
    notifyListeners();
    refreshWeather(force: true);
  }

  Future<Position?> _position() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return null;
      return await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10)),
          );
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshWeather({bool force = false}) async {
    if (!force && _weatherAt != null && DateTime.now().difference(_weatherAt!).inMinutes < 30) return;
    try {
      var target = city;
      _usedLocation = false;
      if (useLocation) {
        final pos = await _position();
        if (pos != null) {
          target = City('Konumun', pos.latitude, pos.longitude);
          _usedLocation = true;
        }
      }
      weather = await fetchWeather(target);
      weatherFailed = false;
      _weatherAt = DateTime.now();
    } catch (_) {
      weatherFailed = true;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------- Android köprüsü

  // Widget ve bildirimler için aktif rutinleri yaz, sonra yenile
  void _pushNative() {
    _p.setString(
      'native_routines',
      jsonEncode([
        for (final r in routines)
          {'id': r.id, 'name': r.name, 'hour': timeOf(r).hour, 'minute': timeOf(r).minute},
      ]),
    );
    _nativeRefresh();
  }

  void _nativeRefresh() {
    if (kIsWeb) return;
    _native.invokeMethod('refresh').catchError((_) => null);
  }

  // Uygulama öne gelince: widget / bildirimden yapılan onayları oku
  // Yeni onay varsa kazanılan XP'yi döndürür.
  Future<int> onResume() async {
    await _p.reload();
    _loadDone();
    final gain = syncXp();
    updateInsight();
    notifyListeners();
    refreshWeather();
    _nativeRefresh();
    return gain;
  }

  // ---------------------------------------------------------- oyunlaştırma

  int get level => levelOf(xp);
  int get levelXp => xpIntoLevel(xp);
  int get levelNeed => xpForNext(xp);

  List<GameBadge> get badges =>
      buildBadges(totalDone: totalDone, bestStreak: bestStreak, perfectEver: perfectEver, level: level);

  void _saveGame() {
    _p.setInt('xp_total', xp);
    _p.setInt('total_done', totalDone);
    _p.setInt('best_streak', bestStreak);
    _p.setBool('perfect_ever', perfectEver);
    _p.setStringList('xp_awarded', _awarded.toList());
  }

  // Aynı onay iki kez sayılmaz: her "<gün>_<rutinId>" anahtarı bir kez ödüllendirilir.
  bool _award(String key) {
    if (!_awarded.add(key)) return false;
    xp += kXpPerRoutine;
    totalDone++;
    return true;
  }

  bool _revoke(String key) {
    if (!_awarded.remove(key)) return false;
    xp = (xp - kXpPerRoutine).clamp(0, 1 << 30);
    totalDone = (totalDone - 1).clamp(0, 1 << 30);
    return true;
  }

  // Rutin onayı dışı bonus XP (challenge ödülü). Tekrar vermeyi engellemek çağıranın işi
  // (lib/social/social_state.dart sonucu kalıcı işaretleyip sonra çağırır).
  void addBonusXp(int amount) {
    if (amount <= 0) return;
    xp += amount;
    _saveGame();
    notifyListeners();
  }

  void _updateMilestones() {
    final s = streak;
    if (s > bestStreak) bestStreak = s;
    if (totalToday > 0 && doneToday == totalToday) perfectEver = true;
  }

  // rdone_ anahtarlarını tara (widget / bildirim onayları dahil), yeni olanlara XP ver.
  int syncXp() {
    final ids = {for (final r in allRoutines) r.id};
    var gained = 0;
    for (final k in _p.getKeys()) {
      final m = RegExp(r'^rdone_(\d{4}-\d{2}-\d{2})_(.+)$').firstMatch(k);
      if (m == null || _p.getBool(k) != true || !ids.contains(m.group(2))) continue;
      if (_award('${m.group(1)}_${m.group(2)}')) gained += kXpPerRoutine;
    }
    // Widget'tan geri alınan onayların XP'sini geri çek (tekrar onaylanınca yeniden verilir)
    for (final k in _awarded.toList()) {
      if (_p.getBool('rdone_$k') != true && ids.contains(k.substring(11))) _revoke(k);
    }
    _updateMilestones();
    if (gained > 0 || _awarded.isNotEmpty) _saveGame();
    return gained;
  }

  // Haftalık analiz bildirimi (Pazar 20:00); alarmı Android tarafı kurar.
  Future<bool> setWeeklyInsight(bool v) async {
    weeklyInsight = v;
    _p.setBool('weekly_insight', v);
    notifyListeners();
    var ok = true;
    if (v) {
      try {
        ok = await _native.invokeMethod<bool>('requestNotifPermission') ?? true;
      } catch (_) {}
    }
    _nativeRefresh();
    return ok;
  }

  void setOngoing(bool v) {
    ongoing = v;
    _p.setBool('ongoing', v);
    notifyListeners();
    _nativeRefresh();
  }
}

final AppState app = AppState();
