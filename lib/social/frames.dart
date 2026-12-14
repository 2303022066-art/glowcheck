import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../game.dart';
import '../pixel.dart';

// ===============================================================
// PROFİL ÇERÇEVELERİ
// Seviye arttıkça piksel çerçeve şaşalı hale gelir. Çerçeve her yerde
// (profil, arkadaş listesi, challenge, Bugün başlığı) FramedAvatar ile çizilir.
//
// Kademeler (game.dart seviye eğrisine göre; rutin başı 20 XP, günde ~3 rutinle):
//   Sade   Sev 1-2   (0 XP)
//   Bronz  Sev 3-4   (250 XP,  ~4 gün)
//   Gümüş  Sev 5-7   (700 XP,  ~12 gün)
//   Altın  Sev 8-11  (1750 XP, ~1 ay)
//   Elmas  Sev 12+   (3850 XP, ~2 ay) animasyonlu parıltı
// ===============================================================

class FrameTier {
  final int index;
  final String name;
  final int minLevel;
  final int thickness; // piksel birimi (çerçeve 20 birimlik ızgarada çizilir)
  final Color main;
  final Color light;
  final Color dark;
  final String blurb;
  const FrameTier(this.index, this.name, this.minLevel, this.thickness, this.main, this.light, this.dark, this.blurb);

  int get minXp => totalXpForLevel(minLevel);
  bool get animated => index >= 3;
}

const List<FrameTier> kFrameTiers = [
  FrameTier(0, 'Sade', 1, 1, Color(0xFF8A8A8A), Color(0xFFB4B4B4), Color(0xFF5A5A5A), 'Her yolculuk sade bir çerçeveyle başlar.'),
  FrameTier(1, 'Bronz', 3, 2, Color(0xFFB87333), Color(0xFFE0A56A), Color(0xFF6E4120), 'Köşelerde bronz çıtalar.'),
  FrameTier(2, 'Gümüş', 5, 2, Color(0xFFC3CAD6), Color(0xFFF2F5FA), Color(0xFF7C8596), 'Parlak gümüş, kenar mücevherleri.'),
  FrameTier(3, 'Altın', 8, 3, Color(0xFFFFC83D), Color(0xFFFFF0A8), Color(0xFFB27A00), 'Taç süslü altın, gezen ışıltı.'),
  FrameTier(4, 'Elmas', 12, 3, Color(0xFF5FE3F5), Color(0xFFC4F7FF), Color(0xFF2A7FB8), 'Renk değiştiren elmas, pırıl pırıl.'),
];

FrameTier frameTierFor(int level) {
  var t = kFrameTiers.first;
  for (final f in kFrameTiers) {
    if (level >= f.minLevel) t = f;
  }
  return t;
}

// Bir sonraki çerçeve (en üstteyse null)
FrameTier? nextFrameTier(int level) {
  for (final f in kFrameTiers) {
    if (f.minLevel > level) return f;
  }
  return null;
}

// ---------------------------------------------------------------
// Avatar renkleri / baş harf
// ---------------------------------------------------------------
const List<Color> _avatarColors = [
  Color(0xFFD9473A),
  Color(0xFF3FA24F),
  Color(0xFF4F7CB8),
  Color(0xFF9A5FB5),
  Color(0xFFD08A2E),
  Color(0xFF3A9C9C),
];

int hashString(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

// 0..1 arası deterministik sayı
double rand01(String key) => (hashString(key) % 100000) / 100000.0;

String initialOf(String name) {
  final t = name.trim();
  if (t.isEmpty) return '?';
  return String.fromCharCode(t.runes.first).toUpperCase().replaceAll('i', 'İ');
}

// ---------------------------------------------------------------
// Çerçeve çizici
// ---------------------------------------------------------------
class _FrameRingPainter extends CustomPainter {
  final FrameTier tier;
  final double t; // 0..1 animasyon
  _FrameRingPainter(this.tier, this.t) : super();

  static const int n = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / n;
    final p = Paint()..isAntiAlias = false;
    Rect r(num x0, num y0, num x1, num y1) =>
        Rect.fromLTRB((x0 * u).floorToDouble(), (y0 * u).floorToDouble(), (x1 * u).ceilToDouble(), (y1 * u).ceilToDouble());

    final th = tier.thickness;
    var main = tier.main;
    var light = tier.light;
    var dark = tier.dark;
    if (tier.index == 4) {
      // Elmas: turkuaz -> mor -> turkuaz
      final k = (math.sin(t * math.pi * 2) + 1) / 2;
      main = Color.lerp(const Color(0xFF5FE3F5), const Color(0xFFB98BFF), k)!;
      dark = Color.lerp(const Color(0xFF2A7FB8), const Color(0xFF6A3FB8), k)!;
    }

    // Halka: dış kare - iç kare - dört dış köşe pikseli
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(r(0, 0, n, n))
      ..addRect(r(th, th, n - th, n - th))
      ..addRect(r(0, 0, 1, 1))
      ..addRect(r(n - 1, 0, n, 1))
      ..addRect(r(0, n - 1, 1, n))
      ..addRect(r(n - 1, n - 1, n, n));
    p.color = main;
    canvas.drawPath(ring, p);

    if (th >= 2) {
      // Kabartma: üst/sol açık, alt/sağ koyu
      p.color = light;
      canvas.drawRect(r(1, 0, n - 1, 1), p);
      canvas.drawRect(r(0, 1, 1, n - 1), p);
      p.color = dark;
      canvas.drawRect(r(1, n - 1, n - 1, n), p);
      canvas.drawRect(r(n - 1, 1, n, n - 1), p);
      // iç kenar çizgisi
      canvas.drawRect(r(th - 1, th - 1, n - th + 1, th), p..color = dark.withValues(alpha: 0.85));
      canvas.drawRect(r(th - 1, th - 1, th, n - th + 1), p);
    }

    // Köşe süsleri
    if (tier.index >= 1) _corners(canvas, p, r, main, light, dark);
    if (tier.index >= 2) _edgeGems(canvas, p, r, light, dark);
    if (tier.index == 3) _crown(canvas, p, r, light, dark);
    if (tier.animated) _shine(canvas, p, r);
    if (tier.index == 4) _sparkles(canvas, p, r);
  }

  void _corners(Canvas canvas, Paint p, Rect Function(num, num, num, num) r, Color main, Color light, Color dark) {
    final s = tier.index == 1 ? 3 : 4;
    // Yerel koordinat (sol üst köşe) -> dört köşeye yansıt
    Rect m(int cx, int cy, num x0, num y0, num x1, num y1) =>
        r(cx == 0 ? x0 : n - x1, cy == 0 ? y0 : n - y1, cx == 0 ? x1 : n - x0, cy == 0 ? y1 : n - y0);
    for (final c in const [[0, 0], [1, 0], [0, 1], [1, 1]]) {
      p.color = tier.index >= 3 ? tier.light : main;
      canvas.drawRect(m(c[0], c[1], 1, 0, s, 1), p); // üst satır (dış köşe pikseli hariç)
      canvas.drawRect(m(c[0], c[1], 0, 1, s, s), p);
      p.color = dark;
      canvas.drawRect(m(c[0], c[1], 1, 1, 2, 2), p); // çekirdek
      if (tier.index >= 2) {
        p.color = light;
        canvas.drawRect(m(c[0], c[1], s - 1, s - 1, s, s), p); // iç uç parıltısı
      }
    }
  }

  void _edgeGems(Canvas canvas, Paint p, Rect Function(num, num, num, num) r, Color light, Color dark) {
    // Her kenarın ortasında 2 birimlik mücevher
    final gem = tier.index == 4 ? const Color(0xFFE8FDFF) : (tier.index == 3 ? const Color(0xFFE5483A) : const Color(0xFF5FB4F0));
    for (final g in [
      [9, 0, 11, 2],
      [9, n - 2, 11, n],
      [0, 9, 2, 11],
      [n - 2, 9, n, 11],
    ]) {
      p.color = dark;
      canvas.drawRect(r(g[0] - (g[0] == 9 ? 0 : 0), g[1], g[2], g[3]), p);
      p.color = gem;
      canvas.drawRect(r(g[0], g[1], g[2] - 1, g[3] - 1), p);
      p.color = Colors.white.withValues(alpha: 0.85);
      canvas.drawRect(r(g[0], g[1], g[0] + 1, g[1] + 1), p);
    }
  }

  void _crown(Canvas canvas, Paint p, Rect Function(num, num, num, num) r, Color light, Color dark) {
    // Üst ortada küçük taç: üç diş
    p.color = tier.dark;
    canvas.drawRect(r(7, 0, 13, 1), p);
    p.color = tier.light;
    canvas.drawRect(r(7, 0, 8, 2), p);
    canvas.drawRect(r(9, 0, 11, 2), p);
    canvas.drawRect(r(12, 0, 13, 2), p);
  }

  // Çerçeve çevresinde gezen ışıltı
  void _shine(Canvas canvas, Paint p, Rect Function(num, num, num, num) r) {
    final th = tier.thickness;
    final per = 4 * (n - 1);
    final head = (t * per).floor();
    for (var k = 0; k < 5; k++) {
      var i = (head - k) % per;
      if (i < 0) i += per;
      int x, y;
      int dx = 0, dy = 0;
      if (i < n - 1) {
        x = i; y = 0; dy = 1;
      } else if (i < 2 * (n - 1)) {
        x = n - 1; y = i - (n - 1); dx = -1;
      } else if (i < 3 * (n - 1)) {
        x = n - 1 - (i - 2 * (n - 1)); y = n - 1; dy = -1;
      } else {
        x = 0; y = n - 1 - (i - 3 * (n - 1)); dx = 1;
      }
      final a = (1 - k / 5.0);
      p.color = Colors.white.withValues(alpha: 0.95 * a);
      final x1 = dx == 0 ? x + 1 : (dx > 0 ? x + th : x + 1);
      final x0 = dx < 0 ? x - th + 1 : x;
      final y1 = dy == 0 ? y + 1 : (dy > 0 ? y + th : y + 1);
      final y0 = dy < 0 ? y - th + 1 : y;
      canvas.drawRect(r(x0, y0, x1, y1), p);
    }
  }

  // Elmas: köşelerde yanıp sönen artı biçimli yıldızlar
  void _sparkles(Canvas canvas, Paint p, Rect Function(num, num, num, num) r) {
    const spots = [
      [3, 3, 0.0],
      [16, 4, 0.25],
      [4, 16, 0.5],
      [15, 15, 0.75],
      [10, 2, 0.4],
      [2, 10, 0.9],
    ];
    for (final s in spots) {
      final ph = ((t + (s[2] as double)) % 1.0);
      final a = (1 - (ph - 0.5).abs() * 2).clamp(0.0, 1.0); // 0..1..0
      if (a < 0.25) continue;
      final x = (s[0] as int), y = (s[1] as int);
      p.color = const Color(0xFF8FEFFF).withValues(alpha: a);
      canvas.drawRect(r(x - 1, y - 1, x + 2, y + 2), p..color = const Color(0xFF8FEFFF).withValues(alpha: a * 0.25));
      p.color = Colors.white.withValues(alpha: a);
      canvas.drawRect(r(x, y - 1, x + 1, y + 2), p);
      canvas.drawRect(r(x - 1, y, x + 2, y + 1), p);
    }
  }

  @override
  bool shouldRepaint(_FrameRingPainter o) => o.tier != tier || o.t != t;
}

// ---------------------------------------------------------------
// Avatar içeriği (baş harf veya piksel avatar)
// ---------------------------------------------------------------
class _IdenticonPainter extends CustomPainter {
  final String seed;
  _IdenticonPainter(this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    final h = hashString(seed);
    final color = _avatarColors[h % _avatarColors.length];
    final p = Paint()..isAntiAlias = false;
    p.color = Color.lerp(color, Colors.black, 0.62)!;
    canvas.drawRect(Offset.zero & size, p);
    p.color = Color.lerp(color, Colors.white, 0.15)!;
    const g = 7;
    final c = size.width / g;
    for (var y = 0; y < g; y++) {
      for (var x = 0; x < 4; x++) {
        final on = ((h >> ((y * 4 + x) % 28)) ^ (h >> (x + 3))) & 1 == 1;
        if (!on) continue;
        for (final xx in {x, g - 1 - x}) {
          canvas.drawRect(
              Rect.fromLTWH((xx * c).floorToDouble(), (y * c).floorToDouble(), c.ceilToDouble(), c.ceilToDouble()), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_IdenticonPainter o) => o.seed != seed;
}

class FramedAvatar extends StatefulWidget {
  final String name;
  final int level;
  final double size; // çerçeve dahil toplam boyut
  final String style; // 'letter' | 'pixel'
  final bool animate;
  final FrameTier? tier; // verilirse seviye yerine bu kademe (önizleme)
  const FramedAvatar({
    super.key,
    required this.name,
    required this.level,
    this.size = 48,
    this.style = 'letter',
    this.animate = true,
    this.tier,
  });

  @override
  State<FramedAvatar> createState() => _FramedAvatarState();
}

class _FramedAvatarState extends State<FramedAvatar> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  FrameTier get _tier => widget.tier ?? frameTierFor(widget.level);

  void _sync() {
    final need = widget.animate && _tier.animated;
    if (need && _c == null) {
      _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();
    } else if (!need && _c != null) {
      _c!.dispose();
      _c = null;
    }
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(FramedAvatar old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tier = _tier;
    final s = widget.size;
    final inset = (tier.thickness * s / 20).floorToDouble();
    final inner = s - inset * 2;
    final color = _avatarColors[hashString(widget.name) % _avatarColors.length];
    final content = widget.style == 'pixel'
        ? CustomPaint(size: Size(inner, inner), painter: _IdenticonPainter(widget.name))
        : Container(
            width: inner,
            height: inner,
            color: color,
            alignment: Alignment.center,
            child: Text(
              initialOf(widget.name),
              style: TextStyle(fontFamily: kPixelFont, fontSize: inner * 0.82, height: 1, color: Colors.white),
            ),
          );
    final c = _c;
    final disable = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        children: [
          Positioned(left: inset, top: inset, width: inner, height: inner, child: content),
          Positioned.fill(
            child: c == null || disable
                ? CustomPaint(painter: _FrameRingPainter(tier, 0.12))
                : AnimatedBuilder(
                    animation: c,
                    builder: (_, _) => CustomPaint(painter: _FrameRingPainter(tier, c.value)),
                  ),
          ),
        ],
      ),
    );
  }
}
