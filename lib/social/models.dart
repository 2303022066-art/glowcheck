// Sosyal özelliklerin veri modelleri (JSON'a çevrilebilir, sunucuya taşınmaya hazır)

const String kMeId = 'me';

class Friend {
  final String id;
  final String name;
  final String code; // arkadaşlık kodu (GLOW-XXXX); rehberden eklenenlerde boş olabilir
  final String source; // 'code' | 'contact' | 'manual'
  final int baseXp; // eklendiği andaki (taklit) toplam XP
  final double diligence; // 0..1: rutinleri yapma eğilimi (demo)
  final DateTime addedAt;

  const Friend({
    required this.id,
    required this.name,
    required this.code,
    required this.source,
    required this.baseXp,
    required this.diligence,
    required this.addedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'source': source,
        'baseXp': baseXp,
        'diligence': diligence,
        'addedAt': addedAt.toIso8601String(),
      };

  factory Friend.fromJson(Map<String, dynamic> j) => Friend(
        id: j['id'] as String,
        name: j['name'] as String,
        code: (j['code'] as String?) ?? '',
        source: (j['source'] as String?) ?? 'code',
        baseXp: (j['baseXp'] as num?)?.toInt() ?? 0,
        diligence: (j['diligence'] as num?)?.toDouble() ?? 0.7,
        addedAt: DateTime.tryParse(j['addedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

// Challenge'ın ortak rutin listesindeki bir görev.
// routineId doluysa kullanıcının gerçek rutinine bağlıdır (onay oradan gelir).
class ChallengeTask {
  final String id;
  final String title;
  final String? routineId;
  const ChallengeTask(this.id, this.title, {this.routineId});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'routineId': routineId};
  factory ChallengeTask.fromJson(Map<String, dynamic> j) =>
      ChallengeTask(j['id'] as String, j['title'] as String, routineId: j['routineId'] as String?);
}

class Standing {
  final String id; // 'me' ya da arkadaş kimliği
  final String name;
  final int xp; // sıralama anındaki toplam XP (çerçeve için)
  final int points;
  final int fullDays;
  const Standing({required this.id, required this.name, required this.xp, required this.points, required this.fullDays});

  bool get isMe => id == kMeId;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'xp': xp, 'points': points, 'fullDays': fullDays};
  factory Standing.fromJson(Map<String, dynamic> j) => Standing(
        id: j['id'] as String,
        name: j['name'] as String,
        xp: (j['xp'] as num?)?.toInt() ?? 0,
        points: (j['points'] as num).toInt(),
        fullDays: (j['fullDays'] as num?)?.toInt() ?? 0,
      );
}

class ChallengeResult {
  final List<String> winnerIds; // boşsa kazanan yok
  final List<Standing> standings; // sıralı
  final int xpGained; // kullanıcının aldığı XP
  final bool xpGranted;
  final bool celebrated; // kutlama ekranı gösterildi mi
  final DateTime finishedAt;

  const ChallengeResult({
    required this.winnerIds,
    required this.standings,
    required this.xpGained,
    required this.xpGranted,
    required this.celebrated,
    required this.finishedAt,
  });

  bool get iWon => winnerIds.contains(kMeId);

  List<Standing> get winners => standings.where((s) => winnerIds.contains(s.id)).toList();

  ChallengeResult copyWith({bool? xpGranted, bool? celebrated}) => ChallengeResult(
        winnerIds: winnerIds,
        standings: standings,
        xpGained: xpGained,
        xpGranted: xpGranted ?? this.xpGranted,
        celebrated: celebrated ?? this.celebrated,
        finishedAt: finishedAt,
      );

  Map<String, dynamic> toJson() => {
        'winnerIds': winnerIds,
        'standings': [for (final s in standings) s.toJson()],
        'xpGained': xpGained,
        'xpGranted': xpGranted,
        'celebrated': celebrated,
        'finishedAt': finishedAt.toIso8601String(),
      };

  factory ChallengeResult.fromJson(Map<String, dynamic> j) => ChallengeResult(
        winnerIds: [for (final x in j['winnerIds'] as List) x as String],
        standings: [for (final x in j['standings'] as List) Standing.fromJson(Map<String, dynamic>.from(x as Map))],
        xpGained: (j['xpGained'] as num?)?.toInt() ?? 0,
        xpGranted: j['xpGranted'] as bool? ?? false,
        celebrated: j['celebrated'] as bool? ?? false,
        finishedAt: DateTime.tryParse(j['finishedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class Challenge {
  final String id;
  final String title;
  final DateTime weekStart; // Pazartesi (yalnızca tarih)
  final List<String> friendIds;
  final List<ChallengeTask> tasks;
  final DateTime createdAt;
  final bool forceEnd; // yalnızca debug testi: haftayı bitmiş say
  final ChallengeResult? result;

  const Challenge({
    required this.id,
    required this.title,
    required this.weekStart,
    required this.friendIds,
    required this.tasks,
    required this.createdAt,
    this.forceEnd = false,
    this.result,
  });

  DateTime get weekEnd => weekStart.add(const Duration(days: 6)); // Pazar

  Challenge copyWith({List<String>? friendIds, bool? forceEnd, ChallengeResult? result}) => Challenge(
        id: id,
        title: title,
        weekStart: weekStart,
        friendIds: friendIds ?? this.friendIds,
        tasks: tasks,
        createdAt: createdAt,
        forceEnd: forceEnd ?? this.forceEnd,
        result: result ?? this.result,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'weekStart': weekStart.toIso8601String(),
        'friendIds': friendIds,
        'tasks': [for (final t in tasks) t.toJson()],
        'createdAt': createdAt.toIso8601String(),
        'forceEnd': forceEnd,
        'result': result?.toJson(),
      };

  factory Challenge.fromJson(Map<String, dynamic> j) => Challenge(
        id: j['id'] as String,
        title: j['title'] as String,
        weekStart: DateTime.parse(j['weekStart'] as String),
        friendIds: [for (final x in j['friendIds'] as List) x as String],
        tasks: [for (final x in j['tasks'] as List) ChallengeTask.fromJson(Map<String, dynamic>.from(x as Map))],
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        forceEnd: j['forceEnd'] as bool? ?? false,
        result: j['result'] == null ? null : ChallengeResult.fromJson(Map<String, dynamic>.from(j['result'] as Map)),
      );
}

// Bir günün tarih-only karşılığı (saat dilimi/yaz saati sorunu olmasın diye UTC)
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime mondayOf(DateTime d) => dateOnly(d).subtract(Duration(days: d.weekday - 1));

String ymdOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
