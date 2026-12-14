// Oyunlaştırma: XP, seviye, rozetler (saf hesaplar, durum state.dart'ta)

const int kXpPerRoutine = 20;

// Seviye 1: 0-99 XP, sonraki seviyeler 50 XP daha pahalı (100, 150, 200 ...)
int levelOf(int xp) => _walk(xp).$1;
int xpIntoLevel(int xp) => _walk(xp).$2;
int xpForNext(int xp) => _walk(xp).$3;

(int, int, int) _walk(int xp) {
  var level = 1;
  var need = 100;
  var rest = xp < 0 ? 0 : xp;
  while (rest >= need) {
    rest -= need;
    level++;
    need += 50;
  }
  return (level, rest, need);
}

String levelTitle(int level) {
  if (level < 3) return 'Fide';
  if (level < 5) return 'Filiz';
  if (level < 8) return 'Yaprak';
  if (level < 12) return 'Olgun';
  return 'Usta Domates';
}

class GameBadge {
  final String id;
  final String title;
  final String desc;
  final String icon; // check | flame | tomato | star | trophy
  final bool unlocked;
  const GameBadge(this.id, this.title, this.desc, this.icon, this.unlocked);
}

List<GameBadge> buildBadges({
  required int totalDone,
  required int bestStreak,
  required bool perfectEver,
  required int level,
}) =>
    [
      GameBadge('first', 'İlk Onay', 'İlk rutinini onayla', 'check', totalDone >= 1),
      GameBadge('ten', '10 Onay', 'Toplam 10 rutin onayla', 'check', totalDone >= 10),
      GameBadge('s3', '3 Gün Seri', 'Üst üste 3 gün', 'flame', bestStreak >= 3),
      GameBadge('s7', '7 Gün Seri', 'Üst üste 7 gün', 'flame', bestStreak >= 7),
      GameBadge('s30', '30 Gün Seri', 'Üst üste 30 gün', 'flame', bestStreak >= 30),
      GameBadge('perfect', 'Tam Gün', 'Bir günün tüm rutinleri', 'tomato', perfectEver),
      GameBadge('lv5', 'Seviye 5', 'Seviye 5\'e ulaş', 'star', level >= 5),
      GameBadge('lv10', 'Seviye 10', 'Seviye 10\'a ulaş', 'trophy', level >= 10),
    ];

// ---------------------------------------------------------------
// Sosyal / challenge genişlemesi (lib/social/ buradan okur)
// ---------------------------------------------------------------
const int kChallengePointsPerTask = 10; // challenge puanı: yapılan rutin başına
const int kChallengeFullDayBonus = 20; // challenge puanı: günün tüm görevleri yapılınca
const int kXpChallengeParticipate = 25; // hafta bitince katılan herkese XP
const int kXpChallengeWin = 75; // kazanana ek XP

// Verilen seviyeye ulaşmak için gereken toplam XP (levelOf'un tersi)
int totalXpForLevel(int level) {
  var total = 0;
  var need = 100;
  for (var l = 1; l < level; l++) {
    total += need;
    need += 50;
  }
  return total;
}
