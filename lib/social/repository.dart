import 'dart:convert';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import 'frames.dart';
import 'models.dart';

class SocialException implements Exception {
  final String message;
  const SocialException(this.message);
  @override
  String toString() => message;
}

// ===============================================================
// SocialRepository: arkadaş ve challenge verisine TEK erişim noktası.
//
// SUNUCU BAĞLANINCA BU ARAYÜZÜN YENİ BİR UYGULAMASI (ör. FirebaseSocialRepository /
// SupabaseSocialRepository) yazılır; LocalDemoSocialRepository yerine
// social_state.dart içinde onu vermek yeterlidir. Arayüz dışındaki kod
// (sayfalar, puanlama, hafta değerlendirme) değişmez.
// Sunucu sürümünde "friend*" metotları arkadaşların gerçek ilerlemesini
// (önbellekten) döndürür; kazananı ve bildirimi sunucu tüm katılımcılara
// göndereceği için "iki kişinin ekranında kutlama" ancak o zaman çalışır.
// ===============================================================
abstract class SocialRepository {
  Future<void> init();

  /// Bu kullanıcının arkadaşlık kodu (GLOW-7K3P)
  String get myCode;

  // ---- arkadaşlar
  List<Friend> get friends;
  Future<Friend> addFriendByCode(String code);
  Future<Friend> addFriendFromContact(String name, {String? phone});
  Future<Friend> addFriendManual(String name);
  Future<void> removeFriend(String id);

  // ---- challenge'lar
  List<Challenge> get challenges;
  Future<void> saveChallenge(Challenge c);
  Future<void> deleteChallenge(String id);

  // ---- kullanıcının kendi (bağlı olmayan) challenge onayları
  bool myCheck(String challengeId, String day, String taskId);
  Future<void> setMyCheck(String challengeId, String day, String taskId, bool done);

  // ---- arkadaşların ilerlemesi (demo: taklit, sunucu: gerçek)
  /// Arkadaş, challenge'ın [dayIdx]. gününde [task]'ı yaptı mı?
  bool friendTaskDone(Challenge c, Friend f, int dayIdx, ChallengeTask task, DateTime now);

  /// Arkadaşın bu hafta (Pzt..şimdi) yaptığı rutin sayısı ve olası sayı
  ({int done, int possible}) friendWeek(Friend f, DateTime now);

  /// Arkadaşın şu anki toplam XP'si
  int friendTotalXp(Friend f, DateTime now);
}

// ===============================================================
// Cihazda çalışan demo uygulaması: arkadaş verisi taklit edilir,
// tarih + arkadaş kimliğinden tohumlanır (deterministik).
// GERÇEK EŞLEŞME YOK; sunucu bağlanınca bu sınıf değişecek.
// ===============================================================
class LocalDemoSocialRepository implements SocialRepository {
  late SharedPreferences _p;
  String _code = '';
  final List<Friend> _friends = [];
  final List<Challenge> _challenges = [];
  final Set<String> _checks = {};

  static const _names = [
    'Ayşe', 'Mehmet', 'Elif', 'Can', 'Zeynep', 'Burak', 'Selin', 'Deniz', 'Ece', 'Kerem', 'Defne', 'Mert',
    'Gizem', 'Emre', 'Naz', 'Onur',
  ];
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  @override
  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    _code = _p.getString('social_code') ?? '';
    if (_code.isEmpty) {
      final r = math.Random.secure();
      _code = 'GLOW-${List.generate(4, (_) => _alphabet[r.nextInt(_alphabet.length)]).join()}';
      await _p.setString('social_code', _code);
    }
    try {
      _friends
        ..clear()
        ..addAll([
          for (final j in jsonDecode(_p.getString('social_friends') ?? '[]') as List)
            Friend.fromJson(Map<String, dynamic>.from(j as Map)),
        ]);
      _challenges
        ..clear()
        ..addAll([
          for (final j in jsonDecode(_p.getString('social_challenges') ?? '[]') as List)
            Challenge.fromJson(Map<String, dynamic>.from(j as Map)),
        ]);
    } catch (_) {
      // bozuk veri: sıfırdan başla
    }
    _checks
      ..clear()
      ..addAll(_p.getStringList('social_checks') ?? const []);
  }

  @override
  String get myCode => _code;

  @override
  List<Friend> get friends => List.unmodifiable(_friends);

  Future<void> _saveFriends() => _p.setString('social_friends', jsonEncode([for (final f in _friends) f.toJson()]));
  Future<void> _saveChallenges() =>
      _p.setString('social_challenges', jsonEncode([for (final c in _challenges) c.toJson()]));

  // Biçim: GLOW-XXXX (karışan 0/O/1/I harfleri yok)
  static String? normalizeCode(String raw) {
    var s = raw.toUpperCase().replaceAll(RegExp(r'[\s_]'), '');
    if (s.startsWith('GLOW') && !s.startsWith('GLOW-')) s = 'GLOW-${s.substring(4)}';
    if (!RegExp(r'^GLOW-[A-HJ-NP-Z2-9]{4}$').hasMatch(s)) return null;
    return s;
  }

  Friend _generate({required String id, required String name, required String code, required String source}) {
    final xp = (100 + math.pow(rand01('xp|$id'), 1.6) * 4300).round();
    final d = 0.5 + rand01('dil|$id') * 0.45;
    return Friend(id: id, name: name, code: code, source: source, baseXp: xp, diligence: d, addedAt: DateTime.now());
  }

  @override
  Future<Friend> addFriendByCode(String code) async {
    final c = normalizeCode(code);
    if (c == null) {
      throw const SocialException('Kod GLOW-XXXX biçiminde olmalı (örn. GLOW-7K3P).');
    }
    if (c == _code) throw const SocialException('Bu senin kendi kodun. Arkadaşının kodunu gir.');
    final id = 'c_$c';
    if (_friends.any((f) => f.id == id)) throw const SocialException('Bu arkadaş zaten listende.');
    // DEMO: kod, ad ve ilerleme taklit edilerek üretilir. Sunucuda burada kod sorgulanır.
    final name = _names[hashString(c) % _names.length];
    final f = _generate(id: id, name: name, code: c, source: 'code');
    _friends.add(f);
    await _saveFriends();
    return f;
  }

  @override
  Future<Friend> addFriendFromContact(String name, {String? phone}) async {
    final n = name.trim();
    if (n.isEmpty) throw const SocialException('İsim boş olamaz.');
    final id = 'k_${hashString('$n|${phone ?? ''}').toRadixString(16)}';
    if (_friends.any((f) => f.id == id)) throw const SocialException('Bu kişi zaten arkadaş listende.');
    final f = _generate(id: id, name: n, code: '', source: 'contact');
    _friends.add(f);
    await _saveFriends();
    return f;
  }

  @override
  Future<Friend> addFriendManual(String name) async {
    final n = name.trim();
    if (n.isEmpty) throw const SocialException('İsim boş olamaz.');
    final id = 'm_${hashString('$n|manual').toRadixString(16)}';
    if (_friends.any((f) => f.id == id)) throw const SocialException('Bu isimde bir arkadaşın zaten var.');
    final f = _generate(id: id, name: n, code: '', source: 'manual');
    _friends.add(f);
    await _saveFriends();
    return f;
  }

  @override
  Future<void> removeFriend(String id) async {
    _friends.removeWhere((f) => f.id == id);
    await _saveFriends();
  }

  @override
  List<Challenge> get challenges => List.unmodifiable(_challenges);

  @override
  Future<void> saveChallenge(Challenge c) async {
    final i = _challenges.indexWhere((x) => x.id == c.id);
    if (i >= 0) {
      _challenges[i] = c;
    } else {
      _challenges.add(c);
    }
    await _saveChallenges();
  }

  @override
  Future<void> deleteChallenge(String id) async {
    _challenges.removeWhere((c) => c.id == id);
    _checks.removeWhere((k) => k.startsWith('$id|'));
    await _saveChallenges();
    await _p.setStringList('social_checks', _checks.toList());
  }

  @override
  bool myCheck(String challengeId, String day, String taskId) => _checks.contains('$challengeId|$day|$taskId');

  @override
  Future<void> setMyCheck(String challengeId, String day, String taskId, bool done) async {
    final k = '$challengeId|$day|$taskId';
    if (done ? _checks.add(k) : _checks.remove(k)) {
      await _p.setStringList('social_checks', _checks.toList());
    }
  }

  // ---- taklit ilerleme

  @override
  bool friendTaskDone(Challenge c, Friend f, int dayIdx, ChallengeTask task, DateTime now) {
    final todayIdx = c.forceEnd ? 7 : dateOnly(now).difference(c.weekStart).inDays;
    if (dayIdx > todayIdx) return false;
    final key = '${f.id}|${c.id}|$dayIdx|${task.id}';
    final weekend = dayIdx >= 5 ? 0.92 : 1.0;
    if (rand01('d|$key') >= f.diligence * weekend) return false;
    if (dayIdx < todayIdx) return true;
    // bugün: gün içinde yavaş yavaş dolsun
    final at = 7 + rand01('t|$key') * 14;
    return now.hour + now.minute / 60 >= at;
  }

  @override
  ({int done, int possible}) friendWeek(Friend f, DateTime now) {
    final todayIdx = dateOnly(now).difference(mondayOf(now)).inDays;
    final monday = mondayOf(now);
    var done = 0;
    var possible = 0;
    for (var d = 0; d <= todayIdx; d++) {
      for (var k = 0; k < 3; k++) {
        possible++;
        final key = '${f.id}|w${ymdOf(monday)}|$d|$k';
        if (rand01('d|$key') >= f.diligence) continue;
        if (d == todayIdx && now.hour + now.minute / 60 < 7 + rand01('t|$key') * 14) continue;
        done++;
      }
    }
    return (done: done, possible: possible);
  }

  @override
  int friendTotalXp(Friend f, DateTime now) {
    final days = dateOnly(now).difference(dateOnly(f.addedAt)).inDays.clamp(0, 3650);
    return f.baseXp + (days * 60 * f.diligence).round();
  }
}
