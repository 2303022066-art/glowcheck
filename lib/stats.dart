import 'dart:math' as math;
import 'models.dart';
import 'state.dart';

// ===============================================================
// İSTATİSTİK HESAPLARI (saf Dart, arayüz yok)
// Veri kaynağı: SharedPreferences'taki rdone_<tarih>_<rutinId> ve sdone_...
// ===============================================================

const kMonthNames = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];
const kDayNames = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
const kDayShort = ['PZT', 'SAL', 'ÇAR', 'PER', 'CUM', 'CMT', 'PAZ'];

// Analizde en az bu kadar günlük veri gerekir
const int kMinDays = 7;

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
String pct(double r) => '%${(r * 100).round()}';

enum DoneState { none, partial, full }

// Tek rutinin o günkü durumu
DoneState routineState(Routine r, DateTime d) {
  if (app.doneOn(r, d)) return DoneState.full;
  if (sameDay(d, DateTime.now())) return r.doneCount > 0 ? DoneState.partial : DoneState.none;
  final s = app.prefs.getString('sdone_${ymd(d)}_${r.id}');
  return (s != null && s.isNotEmpty) ? DoneState.partial : DoneState.none;
}

// Kısmi yapılan adım sayısı (detay gösterimi için)
int partialSteps(Routine r, DateTime d) {
  if (sameDay(d, DateTime.now())) return r.doneCount;
  final s = app.prefs.getString('sdone_${ymd(d)}_${r.id}') ?? '';
  return s.split(',').where((e) => e.isNotEmpty).length;
}

class DaySummary {
  final DateTime date;
  final int total;
  final int full;
  final int partial;
  const DaySummary(this.date, this.total, this.full, this.partial);

  DoneState get state {
    if (total == 0 || (full == 0 && partial == 0)) return DoneState.none;
    return full == total ? DoneState.full : DoneState.partial;
  }

  double get rate => total == 0 ? 0 : full / total;
}

DaySummary summarize(DateTime d, List<Routine> rs) {
  var full = 0, partial = 0;
  for (final r in rs) {
    switch (routineState(r, d)) {
      case DoneState.full:
        full++;
      case DoneState.partial:
        partial++;
      case DoneState.none:
        break;
    }
  }
  return DaySummary(dayOnly(d), rs.length, full, partial);
}

// Etkin rutinler için kaydedilmiş en eski gün (yoksa null)
DateTime? firstDataDay(List<Routine> rs) {
  final ids = {for (final r in rs) r.id};
  final re = RegExp(r'^(rdone|sdone)_(\d{4}-\d{2}-\d{2})_(.+)$');
  String? best;
  final p = app.prefs;
  for (final k in p.getKeys()) {
    final m = re.firstMatch(k);
    if (m == null || !ids.contains(m.group(3))) continue;
    final ok = m.group(1) == 'rdone' ? p.getBool(k) == true : ((p.getString(k) ?? '').isNotEmpty);
    if (!ok) continue;
    final day = m.group(2)!;
    if (best == null || day.compareTo(best) < 0) best = day;
  }
  if (best == null) return null;
  final parts = best.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

class PeriodStats {
  final List<DaySummary> days; // sayılan günler (eskiden yeniye)
  final List<Routine> routines;
  final int done;
  final int possible;
  final List<double?> weekdayRate; // 7 gün, veri azsa null
  final List<int> weekdayCount;
  final Map<String, double> routineRate;
  final int longestStreak;
  const PeriodStats(this.days, this.routines, this.done, this.possible, this.weekdayRate, this.weekdayCount,
      this.routineRate, this.longestStreak);

  int get dayCount => days.length;
  bool get enough => dayCount >= kMinDays;
  double get rate => possible == 0 ? 0 : done / possible;
  int get activeDays => days.where((d) => d.full > 0).length;

  int? get bestWeekday => _extreme(true);
  int? get worstWeekday => _extreme(false);

  int? _extreme(bool best) {
    int? idx;
    for (var i = 0; i < 7; i++) {
      final r = weekdayRate[i];
      if (r == null) continue;
      if (idx == null || (best ? r > weekdayRate[idx]! : r < weekdayRate[idx]!)) idx = i;
    }
    return idx;
  }

  Routine? routineBy(bool best) {
    Routine? out;
    for (final r in routines) {
      final v = routineRate[r.id];
      if (v == null) continue;
      if (out == null || (best ? v > routineRate[out.id]! : v < routineRate[out.id]!)) out = r;
    }
    return out;
  }
}

PeriodStats computePeriod(List<Routine> rs, DateTime start, DateTime end, DateTime? first) {
  var s = dayOnly(start);
  if (first != null && first.isAfter(s)) s = first;
  final e = dayOnly(end);
  final days = <DaySummary>[];
  // Hiç veri kaydı yoksa gün sayılmaz (yeni kullanıcı %0 görmesin)
  if (first != null) {
    for (var d = s; !d.isAfter(e); d = addDays(d, 1)) {
      days.add(summarize(d, rs));
    }
  }
  var done = 0, possible = 0;
  final wDone = List.filled(7, 0), wPoss = List.filled(7, 0), wCount = List.filled(7, 0);
  final rDone = <String, int>{};
  var longest = 0, run = 0;
  for (final d in days) {
    done += d.full;
    possible += d.total;
    final w = d.date.weekday - 1;
    wDone[w] += d.full;
    wPoss[w] += d.total;
    wCount[w]++;
    if (d.full > 0) {
      run++;
      longest = math.max(longest, run);
    } else {
      run = 0;
    }
    for (final r in rs) {
      if (routineState(r, d.date) == DoneState.full) rDone[r.id] = (rDone[r.id] ?? 0) + 1;
    }
  }
  return PeriodStats(
    days,
    rs,
    done,
    possible,
    [for (var i = 0; i < 7; i++) (wCount[i] >= 2 && wPoss[i] > 0) ? wDone[i] / wPoss[i] : null],
    wCount,
    {for (final r in rs) r.id: days.isEmpty ? 0.0 : (rDone[r.id] ?? 0) / days.length},
    longest,
  );
}

class Analysis {
  final int n; // dönem uzunluğu (gün)
  final PeriodStats cur;
  final PeriodStats prev;
  final List<String> insights;
  const Analysis(this.n, this.cur, this.prev, this.insights);

  bool get hasPrev => prev.enough;
  // Yüzde puanı farkı
  int get deltaPoints => ((cur.rate - prev.rate) * 100).round();
}

String periodName(int n) => switch (n) { 30 => 'son 30 gün', 90 => 'son 3 ay', _ => 'son 6 ay' };
String prevName(int n) => switch (n) { 30 => 'önceki 30 gün', 90 => 'önceki 3 ay', _ => 'önceki 6 ay' };
// Türkçe ek uyumu için hazır kalıplar
String _periodLoc(int n) => switch (n) { 30 => 'Son 30 günde', 90 => 'Son 3 ayda', _ => 'Son 6 ayda' };
String _prevDat(int n) => switch (n) { 30 => 'önceki 30 güne', 90 => 'önceki 3 aya', _ => 'önceki 6 aya' };

Analysis analyze(int n, {List<Routine>? routines}) {
  final rs = routines ?? app.routines;
  final today = dayOnly(DateTime.now());
  final first = firstDataDay(rs);
  // Bugün henüz bir şey yapılmadıysa bugünü yok say (haksız düşüş olmasın)
  final todayDone = summarize(today, rs).full > 0;
  final end = todayDone ? today : addDays(today, -1);
  final start = addDays(today, -(n - 1));
  final cur = computePeriod(rs, start, end, first);
  final prev = computePeriod(rs, addDays(start, -n), addDays(start, -1), first);
  return Analysis(n, cur, prev, cur.enough ? _insights(n, cur, prev) : const []);
}

List<String> _insights(int n, PeriodStats cur, PeriodStats prev) {
  final out = <String>[];

  // 1) Önceki döneme göre değişim
  if (prev.enough) {
    final d = ((cur.rate - prev.rate) * 100).round();
    if (d >= 5) {
      out.add('${_periodLoc(n)} ${_prevDat(n)} göre $d puan daha iyisin '
          '(${pct(prev.rate)} → ${pct(cur.rate)}). Böyle devam!');
    } else if (d <= -5) {
      out.add('${_periodLoc(n)} ${_prevDat(n)} göre ${-d} puan geridesin '
          '(${pct(prev.rate)} → ${pct(cur.rate)}). Küçük bir adımla geri dönebilirsin.');
    } else {
      out.add('${_prevDat(n)[0].toUpperCase()}${_prevDat(n).substring(1)} göre istikrarlısın, oranın ${pct(cur.rate)}.');
    }
  }

  // 2) Haftanın en iyi / en zayıf günü
  final b = cur.bestWeekday, w = cur.worstWeekday;
  if (b != null && w != null && b != w) {
    final br = cur.weekdayRate[b]!, wr = cur.weekdayRate[w]!;
    if (br - wr >= 0.10) {
      out.add('${kDayNames[b]} günleri rutinlere uyma oranın ${pct(br)}, haftanın en iyi günü.');
      out.add('${kDayNames[w]} günleri ${pct(wr)} ile en zayıf günün.');
    } else {
      out.add('Haftanın günlerine göre dengeli gidiyorsun, günler arası fark %10\'un altında.');
    }
  }

  // 3) En çok atlanan / en düzenli rutin
  if (cur.routines.length >= 2) {
    final lo = cur.routineBy(false)!, hi = cur.routineBy(true)!;
    final lr = cur.routineRate[lo.id]!, hr = cur.routineRate[hi.id]!;
    if (hr - lr >= 0.10) {
      out.add('En sık atladığın rutin ${lo.name} (${pct(lr)}), en düzenli olduğun ${hi.name} (${pct(hr)}).');
    }
  }

  // 4) Sabah / akşam karşılaştırması
  final morning = cur.routines.where((r) => app.timeOf(r).hour < 12).toList();
  final evening = cur.routines.where((r) => app.timeOf(r).hour >= 17).toList();
  if (morning.isNotEmpty && evening.isNotEmpty) {
    double avg(List<Routine> l) => l.fold(0.0, (s, r) => s + cur.routineRate[r.id]!) / l.length;
    final m = avg(morning), e = avg(evening);
    if ((m - e).abs() >= 0.10) {
      out.add(e < m
          ? 'Akşam rutinlerini sabah rutinlerine göre daha sık atlıyorsun (${pct(e)} / ${pct(m)}).'
          : 'Sabah rutinlerini akşam rutinlerine göre daha sık atlıyorsun (${pct(m)} / ${pct(e)}).');
    }
  }

  // 5) Seri
  if (cur.longestStreak >= 5) {
    out.add('${_periodLoc(n)} en uzun serin ${cur.longestStreak} gün.');
  }
  if (out.isEmpty) out.add('Genel uyum oranın ${pct(cur.rate)}. Devam ettikçe daha çok içgörü çıkacak.');
  return out;
}

// Bildirim için en iyi tek cümle (son 30 gün). Yeterli veri yoksa null.
String? weeklyInsightText() {
  final a = analyze(30);
  if (!a.cur.enough || a.insights.isEmpty) return null;
  return a.insights.first;
}

// Uygulama açılışında / öne gelince çağrılır: Android haftalık bildirimi okur.
void updateInsight() {
  try {
    final t = weeklyInsightText();
    if (t == null) {
      app.prefs.remove('insight_text');
    } else {
      app.prefs.setString('insight_text', t);
    }
  } catch (_) {}
}

// ---------------------------------------------------------------
// DEBUG: gerçekçi örnek geçmiş (yalnızca debug modda Ayarlar'dan)
// ---------------------------------------------------------------
Future<void> seedSampleData() async {
  final rnd = math.Random(42);
  final p = app.prefs;
  const wd = [0.92, 0.80, 0.72, 0.66, 0.38, 0.55, 0.62]; // Pzt..Paz
  const span = 175;
  for (var age = 1; age <= span; age++) {
    final d = addDays(dayOnly(DateTime.now()), -age);
    final missed = rnd.nextDouble() < 0.06;
    // "İyi gün" olasılığı haftanın gününe ve zamanla düzelen eğilime bağlı
    final good = rnd.nextDouble() < wd[d.weekday - 1] * (0.78 + 0.22 * (1 - age / span));
    for (final r in app.routines) {
      final evening = r.hour >= 17;
      final pr = good ? (evening ? 0.78 : 0.95) : (evening ? 0.08 : 0.3);
      final roll = rnd.nextDouble();
      final key = ymd(d);
      await p.remove('rdone_${key}_${r.id}');
      await p.remove('sdone_${key}_${r.id}');
      if (missed) continue;
      if (roll < pr) {
        await p.setBool('rdone_${key}_${r.id}', true);
      } else if (roll < pr + 0.10 && r.steps.length > 1) {
        await p.setString('sdone_${key}_${r.id}', '0');
      }
    }
  }
  await app.onResume();
}
