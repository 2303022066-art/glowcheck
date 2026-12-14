import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../actions.dart';
import '../game.dart';
import '../models.dart';
import '../pixel.dart';
import '../state.dart';
import 'celebration_page.dart';
import 'models.dart';
import 'repository.dart';

enum ChallengePhase { upcoming, active, finished }

class LeaderRow {
  final String id;
  final String name;
  final int totalXp;
  final int value; // sıralama değeri (haftalık XP ya da toplam XP)
  const LeaderRow(this.id, this.name, this.totalXp, this.value);
  bool get isMe => id == kMeId;
}

const MethodChannel _nativeCh = MethodChannel('glowcheck/native');

// Sosyal özelliklerin tek durum nesnesi (app gibi global).
// Veri erişimi repo üzerinden; puanlama, hafta değerlendirme ve XP burada (sunucudan bağımsız).
class SocialState extends ChangeNotifier {
  // Sunucu bağlanınca burası değişecek: ör. FirebaseSocialRepository()
  SocialRepository repo = LocalDemoSocialRepository();
  String avatarStyle = 'letter'; // 'letter' | 'pixel'
  bool _celebrating = false;

  Future<void> init() async {
    await repo.init();
    final p = await SharedPreferences.getInstance();
    avatarStyle = p.getString('social_avatar') ?? 'letter';
  }

  Future<void> setAvatarStyle(String s) async {
    avatarStyle = s;
    final p = await SharedPreferences.getInstance();
    await p.setString('social_avatar', s);
    notifyListeners();
  }

  // ---------------------------------------------------------- ben

  String get myName => app.userName.isEmpty ? 'Ben' : app.userName;
  String get myCode => repo.myCode;

  // ---------------------------------------------------------- arkadaşlar

  List<Friend> get friends => repo.friends;

  Friend? friendById(String id) {
    for (final f in repo.friends) {
      if (f.id == id) return f;
    }
    return null;
  }

  Future<Friend> addByCode(String code) async {
    final f = await repo.addFriendByCode(code);
    notifyListeners();
    return f;
  }

  Future<Friend> addFromContact(String name, {String? phone}) async {
    final f = await repo.addFriendFromContact(name, phone: phone);
    notifyListeners();
    return f;
  }

  Future<Friend> addManual(String name) async {
    final f = await repo.addFriendManual(name);
    notifyListeners();
    return f;
  }

  Future<void> removeFriend(String id) async {
    await repo.removeFriend(id);
    notifyListeners();
  }

  int friendXp(Friend f, [DateTime? now]) => repo.friendTotalXp(f, now ?? DateTime.now());

  // 0..1 bu haftaki uyum (yapılan / olası rutin)
  double friendCompliance(Friend f, [DateTime? now]) {
    final w = repo.friendWeek(f, now ?? DateTime.now());
    return w.possible == 0 ? 0 : w.done / w.possible;
  }

  int friendWeekXp(Friend f, [DateTime? now]) => repo.friendWeek(f, now ?? DateTime.now()).done * kXpPerRoutine;

  // Davet metni (paylaşım sayfasına gider)
  String inviteText() =>
      'Glow Check\'te birlikte rutin challenge\'ı yapalım! 🍅\n'
      'Arkadaşlık kodum: $myCode\n'
      'Uygulamada Sosyal > Arkadaşlar > Kodla katıl alanına bu kodu gir.';

  // ---------------------------------------------------------- challenge'lar

  List<Challenge> get challenges => repo.challenges;

  ChallengePhase phaseOf(Challenge c, [DateTime? now]) {
    final d = dateOnly(now ?? DateTime.now());
    if (c.forceEnd || d.isAfter(c.weekEnd)) return ChallengePhase.finished;
    if (d.isBefore(c.weekStart)) return ChallengePhase.upcoming;
    return ChallengePhase.active;
  }

  List<Challenge> get running {
    final l = challenges.where((c) => phaseOf(c) != ChallengePhase.finished).toList();
    l.sort((a, b) => a.weekStart.compareTo(b.weekStart));
    return l;
  }

  List<Challenge> get past {
    final l = challenges.where((c) => phaseOf(c) == ChallengePhase.finished).toList();
    l.sort((a, b) => b.weekStart.compareTo(a.weekStart));
    return l;
  }

  Challenge? challengeById(String id) {
    for (final c in challenges) {
      if (c.id == id) return c;
    }
    return null;
  }

  // Bugünün haftadaki sırası (0..6); hafta bittiyse 7, başlamadıysa -1
  int todayIndex(Challenge c, [DateTime? now]) {
    if (c.forceEnd) return 7;
    final i = dateOnly(now ?? DateTime.now()).difference(c.weekStart).inDays;
    return i.clamp(-1, 7);
  }

  DateTime dayOf(Challenge c, int dayIdx) => c.weekStart.add(Duration(days: dayIdx));

  Routine? _routineById(String id) {
    for (final r in app.allRoutines) {
      if (r.id == id) return r;
    }
    return null;
  }

  // Kullanıcının görevi o gün yapıp yapmadığı (bağlı rutinde gerçek onaydan)
  bool myTaskDone(Challenge c, int dayIdx, ChallengeTask t) {
    final d = dayOf(c, dayIdx);
    if (dayIdx > todayIndex(c)) return false;
    if (t.routineId != null) {
      final r = _routineById(t.routineId!);
      return r != null && app.doneOn(r, d);
    }
    return repo.myCheck(c.id, ymdOf(d), t.id);
  }

  // Kullanıcı: bugünün görevini tek dokunuşla işaretle / geri al
  Future<void> toggleMyTask(BuildContext context, Challenge c, ChallengeTask t) async {
    final idx = todayIndex(c);
    if (idx < 0 || idx > 6) return;
    if (t.routineId != null) {
      final r = _routineById(t.routineId!);
      if (r == null) return;
      toggleRoutine(context, r); // normal onay: XP, geri alma, widget senkronu
      notifyListeners();
      return;
    }
    HapticFeedback.mediumImpact();
    final now = !myTaskDone(c, idx, t);
    await repo.setMyCheck(c.id, ymdOf(dayOf(c, idx)), t.id, now);
    notifyListeners();
    if (now && context.mounted) {
      final allDone = c.tasks.every((x) => myTaskDone(c, idx, x));
      if (allDone) {
        showPixelCelebration(context, 'TAM GÜN +$kChallengeFullDayBonus');
      }
    }
  }

  // Bir katılımcının o gün her görev için durumu
  List<bool> dayCells(Challenge c, String participantId, int dayIdx, [DateTime? now]) {
    final n = now ?? DateTime.now();
    if (participantId == kMeId) return [for (final t in c.tasks) myTaskDone(c, dayIdx, t)];
    final f = friendById(participantId);
    if (f == null) return [for (final _ in c.tasks) false];
    return [for (final t in c.tasks) repo.friendTaskDone(c, f, dayIdx, t, n)];
  }

  List<String> participantIds(Challenge c) =>
      [kMeId, for (final id in c.friendIds) if (friendById(id) != null) id];

  String nameOf(String id) => id == kMeId ? myName : (friendById(id)?.name ?? '?');

  int xpOf(String id, [DateTime? now]) {
    if (id == kMeId) return app.xp;
    final f = friendById(id);
    return f == null ? 0 : repo.friendTotalXp(f, now ?? DateTime.now());
  }

  // Puan: yapılan görev başına 10, günün tüm görevleri yapıldıysa +20
  ({int points, int fullDays}) scoreOf(Challenge c, String participantId, [DateTime? now]) {
    final last = todayIndex(c, now).clamp(-1, 6);
    var points = 0;
    var full = 0;
    for (var d = 0; d <= last; d++) {
      final cells = dayCells(c, participantId, d, now);
      final done = cells.where((x) => x).length;
      points += done * kChallengePointsPerTask;
      if (c.tasks.isNotEmpty && done == c.tasks.length) {
        points += kChallengeFullDayBonus;
        full++;
      }
    }
    return (points: points, fullDays: full);
  }

  // Canlı sıralama (puan, sonra tam gün)
  List<Standing> standings(Challenge c, [DateTime? now]) {
    final list = [
      for (final id in participantIds(c))
        () {
          final s = scoreOf(c, id, now);
          return Standing(id: id, name: nameOf(id), xp: xpOf(id, now), points: s.points, fullDays: s.fullDays);
        }(),
    ];
    list.sort((a, b) {
      final p = b.points.compareTo(a.points);
      if (p != 0) return p;
      final f = b.fullDays.compareTo(a.fullDays);
      if (f != 0) return f;
      if (a.isMe != b.isMe) return a.isMe ? -1 : 1;
      return a.name.compareTo(b.name);
    });
    return list;
  }


  Future<Challenge> createChallenge({
    required String title,
    required DateTime weekStart,
    required List<String> friendIds,
    required List<ChallengeTask> tasks,
  }) async {
    final c = Challenge(
      id: 'ch_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim().isEmpty ? 'Hafta Challenge\'ı' : title.trim(),
      weekStart: dateOnly(weekStart),
      friendIds: friendIds,
      tasks: tasks,
      createdAt: DateTime.now(),
    );
    await repo.saveChallenge(c);
    notifyListeners();
    return c;
  }

  Future<void> deleteChallenge(String id) async {
    await repo.deleteChallenge(id);
    notifyListeners();
  }

  // ---------------------------------------------------------- DEBUG test yardımcıları

  // Yalnızca debug: kendi (bağlı olmayan) görevlerimi haftanın tüm günleri için doldur
  Future<void> debugFillMyWeek(Challenge c) async {
    if (!kDebugMode) return;
    for (var d = 0; d < 7; d++) {
      for (final t in c.tasks.where((t) => t.routineId == null)) {
        await repo.setMyCheck(c.id, ymdOf(dayOf(c, d)), t.id, true);
      }
    }
    notifyListeners();
  }

  // Yalnızca debug: haftayı bitmiş say ve değerlendir
  Future<void> debugFinish(Challenge c) async {
    if (!kDebugMode) return;
    await repo.saveChallenge(c.copyWith(forceEnd: true));
    notifyListeners();
  }

  // ---------------------------------------------------------- hafta sonu değerlendirmesi

  // Bitmiş ama sonucu yazılmamış challenge'ları değerlendir: kazananı belirle,
  // XP ver, yerel bildirim gönder. Yeni sonuç sayısını döndürür.
  Future<int> evaluateFinished() async {
    var count = 0;
    for (final c in List<Challenge>.of(challenges)) {
      if (c.result != null || phaseOf(c) != ChallengePhase.finished) continue;
      final end = c.forceEnd ? DateTime.now() : c.weekEnd.add(const Duration(days: 1));
      final st = standings(c, end);
      final top = st.isEmpty ? null : st.first;
      final winners = (top == null || top.points == 0)
          ? <String>[]
          : [for (final s in st) if (s.points == top.points && s.fullDays == top.fullDays) s.id];
      final me = st.firstWhere((s) => s.isMe, orElse: () => const Standing(id: kMeId, name: '', xp: 0, points: 0, fullDays: 0));
      final iWon = winners.contains(kMeId);
      final xp = me.points > 0 ? kXpChallengeParticipate + (iWon ? kXpChallengeWin : 0) : 0;
      var res = ChallengeResult(
        winnerIds: winners,
        standings: st,
        xpGained: xp,
        xpGranted: false,
        celebrated: false,
        finishedAt: DateTime.now(),
      );
      // Önce "verildi" işaretini kalıcı yaz, sonra XP ekle (iki kez verilmesin)
      res = res.copyWith(xpGranted: true);
      await repo.saveChallenge(c.copyWith(result: res));
      if (xp > 0) app.addBonusXp(xp);
      await _notifyWinner(c, res);
      count++;
    }
    if (count > 0) notifyListeners();
    return count;
  }

  String winnerHeadline(ChallengeResult r) {
    if (r.winnerIds.isEmpty) return 'Bu hafta kazanan yok';
    final names = [for (final w in r.winners) w.isMe ? 'Sen' : w.name];
    return names.length == 1
        ? 'Bu haftanın kazananı: ${names.first}!'
        : 'Bu haftanın kazananları: ${names.join(' ve ')}!';
  }

  // Yerel bildirim. DEMO: yalnızca bu cihazda gösterilir; "iki kişinin ekranında"
  // bildirim ancak sunucu kazananı tüm katılımcılara (push) gönderince olur.
  Future<void> _notifyWinner(Challenge c, ChallengeResult r) async {
    if (!app.notif) return;
    try {
      final me = r.standings.where((s) => s.isMe).toList();
      final pts = me.isEmpty ? 0 : me.first.points;
      await _nativeCh.invokeMethod('showChallengeNotif', {
        'id': c.id,
        'title': '🏆 ${winnerHeadline(r)}',
        'body': '${c.title} · senin puanın $pts${r.xpGained > 0 ? ' · +${r.xpGained} XP' : ''}',
      });
    } catch (_) {
      // bildirim izni yoksa ya da platform desteklemiyorsa sessizce geç
    }
  }

  // Açılışta / öne gelince: biten haftaları değerlendir, kutlanmamışları göster.
  Future<void> checkFinished(BuildContext context) async {
    if (_celebrating) return;
    _celebrating = true;
    try {
      await evaluateFinished();
      while (context.mounted) {
        final pending = challenges.where((c) => c.result != null && !c.result!.celebrated).toList();
        if (pending.isEmpty) break;
        final c = pending.first;
        await repo.saveChallenge(c.copyWith(result: c.result!.copyWith(celebrated: true)));
        notifyListeners();
        if (!context.mounted) break;
        await Navigator.of(context, rootNavigator: true).push(
          PageRouteBuilder(
            opaque: true,
            transitionDuration: const Duration(milliseconds: 350),
            pageBuilder: (_, _, _) => WinnerCelebrationPage(challenge: c),
            transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
          ),
        );
      }
    } finally {
      _celebrating = false;
    }
  }

  // Kutlamayı tekrar göster (geçmiş listesinden)
  Future<void> replayCelebration(BuildContext context, Challenge c) async {
    if (c.result == null) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => WinnerCelebrationPage(challenge: c, replay: true)),
    );
  }

  // ---------------------------------------------------------- liderlik tablosu

  int _myWeekDone([DateTime? now]) {
    final n = dateOnly(now ?? DateTime.now());
    final monday = mondayOf(n);
    var done = 0;
    for (var d = 0; d <= n.difference(monday).inDays; d++) {
      final day = monday.add(Duration(days: d));
      for (final r in app.allRoutines) {
        if (app.doneOn(r, day)) done++;
      }
    }
    return done;
  }

  int get myWeekXp => _myWeekDone() * kXpPerRoutine;

  // Sen + arkadaşlar; haftalık XP ya da toplam XP'ye göre
  List<LeaderRow> leaderboard({required bool weekly}) {
    final rows = [
      LeaderRow(kMeId, myName, app.xp, weekly ? myWeekXp : app.xp),
      for (final f in friends)
        LeaderRow(f.id, f.name, friendXp(f), weekly ? friendWeekXp(f) : friendXp(f)),
    ];
    rows.sort((a, b) {
      final v = b.value.compareTo(a.value);
      if (v != 0) return v;
      return a.isMe ? -1 : (b.isMe ? 1 : a.name.compareTo(b.name));
    });
    return rows;
  }
}

final SocialState social = SocialState();
