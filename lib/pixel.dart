import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'widgets.dart';

// ===============================================================
// PİKSEL SANATI: hiç görsel dosyası yok, hepsi grid'den çizilir.
// ===============================================================

const String kPixelFont = 'VT323'; // başlık / etiket
const String kPixelFont2 = 'PressStart2P'; // çok küçük başlıklar

// ---- Sprite verileri ('.' boş) ----
const List<String> tomatoRows = [
  '.......GG.......',
  '....GG.GG.GG....',
  '....GGGGGGGG....',
  '.....GGGGGG.....',
  '..RRRRRRRRRRRR..',
  '.RWLRRRRRRRRRRR.',
  '.RLRRRRRRRRRRCR.',
  'RRRRRRRRRRRRCRRR',
  'RRRRCRRRRRRCRRRD',
  'RRRRRCRRRRCRRRRD',
  '.RRRRRCRRCRRRRD.',
  '.RRRRRRCCRRRRDD.',
  '..RRRRRRRRRRDD..',
  '...DDRRRRDDDD...',
  '.....DDDDD......',
];

const List<String> flameRows = [
  '...O....',
  '..OO..O.',
  '..OOO.OO',
  '.OOOOOOO',
  '.OOYYOOO',
  'OOOYYYOO',
  'OOYYYYOO',
  'OOYYYYOO',
  '.OOYYYO.',
  '..OOOO..',
];

const List<String> dumbbellRows = [
  '.#.......#.',
  '###.....###',
  '###########',
  '###########',
  '###.....###',
  '.#.......#.',
];

// Cilt bakımı: damla
const List<String> dropRows = [
  '...#...',
  '...#...',
  '..###..',
  '..###..',
  '.#####.',
  '###.###',
  '##.####',
  '.#####.',
  '..###..',
];

const List<String> starRows = [
  '...#...',
  '...#...',
  '#######',
  '.#####.',
  '..###..',
  '.##.##.',
  '.#...#.',
];

const List<String> checkRows = [
  '......#',
  '.....##',
  '#...##.',
  '##.##..',
  '.###...',
  '..#....',
];

const List<String> trophyRows = [
  '#########',
  '#.#####.#',
  '#.#####.#',
  '.#######.',
  '..#####..',
  '...###...',
  '....#....',
  '...###...',
  '..#####..',
];

const List<String> lockRows = [
  '..###..',
  '.#...#.',
  '.#...#.',
  '#######',
  '#######',
  '###.###',
  '#######',
  '#######',
];

// ---- Renk paleti (sprite harfleri) ----
const Color kTomato = Color(0xFFE5483A);
const Color kTomatoLight = Color(0xFFF0776B);
const Color kTomatoDark = Color(0xFF8A1F18);
const Color kLeaf = Color(0xFF3FA24F);
const Color kLeafDark = Color(0xFF2E7D3E);
const Color kPixelGray = Color(0xFFCFCFCF); // dot-matrix rakam rengi (karanlık)
const Color kFlameYellow = Color(0xFFFFB84D);

Map<String, Color> _tomatoPalette(bool check) => {
      'G': kLeaf,
      'R': kTomato,
      'L': kTomatoLight,
      'D': kTomatoDark,
      'W': Colors.white,
      'C': check ? Colors.white : kTomato,
    };

const Map<String, Color> _flamePalette = {'O': kTomato, 'Y': kFlameYellow};

// ---- 5x7 dot-matrix fontu ----
const Map<String, List<String>> _glyphs = {
  '0': ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
  '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
  '2': ['01110', '10001', '00001', '00010', '00100', '01000', '11111'],
  '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
  '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
  '5': ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
  '6': ['00110', '01000', '10000', '11110', '10001', '10001', '01110'],
  '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
  '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
  '9': ['01110', '10001', '10001', '01111', '00001', '00010', '01100'],
  '/': ['00001', '00001', '00010', '00100', '01000', '10000', '10000'],
  ':': ['00000', '00100', '00100', '00000', '00100', '00100', '00000'],
  '+': ['00000', '00100', '00100', '11111', '00100', '00100', '00000'],
  '-': ['00000', '00000', '00000', '11111', '00000', '00000', '00000'],
  '%': ['11001', '11010', '00010', '00100', '01000', '01011', '10011'],
  ' ': ['00000', '00000', '00000', '00000', '00000', '00000', '00000'],
  'A': ['01110', '10001', '10001', '11111', '10001', '10001', '10001'],
  'C': ['01110', '10001', '10000', '10000', '10000', '10001', '01110'],
  'E': ['11111', '10000', '10000', '11110', '10000', '10000', '11111'],
  'L': ['10000', '10000', '10000', '10000', '10000', '10000', '11111'],
  'M': ['10001', '11011', '10101', '10101', '10001', '10001', '10001'],
  'P': ['11110', '10001', '10001', '11110', '10000', '10000', '10000'],
  'R': ['11110', '10001', '10001', '11110', '10100', '10010', '10001'],
  'S': ['01111', '10000', '10000', '01110', '00001', '00001', '11110'],
  'T': ['11111', '00100', '00100', '00100', '00100', '00100', '00100'],
  'U': ['10001', '10001', '10001', '10001', '10001', '10001', '01110'],
  'V': ['10001', '10001', '10001', '10001', '10001', '01010', '00100'],
  'X': ['10001', '10001', '01010', '00100', '01010', '10001', '10001'],
  'Z': ['11111', '00001', '00010', '00100', '01000', '10000', '11111'],
};

// Piksel renk teması (tema duyarlı)
Color pixelInk(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? kPixelGray : const Color(0xFF2A2A2A);
Color pixelDim(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? const Color(0xFF3A3A3A) : const Color(0xFFD6D6D2);
Color doneGreen(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? kLeaf : kLeafDark;
Color tomatoColor(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? kTomato : const Color(0xFFD13A2C);

// ---------------------------------------------------------------
// Sprite çizici
// ---------------------------------------------------------------
class _SpritePainter extends CustomPainter {
  final List<String> rows;
  final Map<String, Color> palette;
  final Color? mono;
  final double gap; // hücre payı (0..0.3)
  _SpritePainter(this.rows, this.palette, this.mono, this.gap);

  @override
  void paint(Canvas canvas, Size size) {
    final cols = rows.first.length;
    final cell = math.min(size.width / cols, size.height / rows.length);
    final dx = (size.width - cell * cols) / 2;
    final dy = (size.height - cell * rows.length) / 2;
    final paint = Paint()..isAntiAlias = false;
    final g = cell * gap;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < cols; x++) {
        final ch = rows[y][x];
        if (ch == '.') continue;
        final col = mono ?? palette[ch];
        if (col == null) continue;
        paint.color = col;
        canvas.drawRect(Rect.fromLTWH(dx + x * cell + g / 2, dy + y * cell + g / 2, cell - g, cell - g), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SpritePainter o) =>
      o.rows != rows || o.mono != mono || o.gap != gap || o.palette != palette;
}

class PixelSprite extends StatelessWidget {
  final List<String> rows;
  final Map<String, Color> palette;
  final Color? mono;
  final double cell;
  final double gap;
  const PixelSprite(this.rows, {super.key, this.palette = const {}, this.mono, this.cell = 4, this.gap = 0.0});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(rows.first.length * cell, rows.length * cell),
        painter: _SpritePainter(rows, palette, mono, gap),
      );
}

// Piksel domates (maskot / logo). check: onay işaretli sürüm.
class PixelTomato extends StatelessWidget {
  final double cell;
  final bool check;
  const PixelTomato({super.key, this.cell = 4, this.check = true});

  @override
  Widget build(BuildContext context) =>
      PixelSprite(tomatoRows, palette: _tomatoPalette(check), cell: cell, gap: 0.08);
}

class PixelFlame extends StatelessWidget {
  final double cell;
  const PixelFlame({super.key, this.cell = 4});

  @override
  Widget build(BuildContext context) => PixelSprite(flameRows, palette: _flamePalette, cell: cell, gap: 0.08);
}

// Rutin türüne göre piksel ikon
List<String> iconRowsFor(String track) => switch (track) {
      'fitness' => dumbbellRows,
      'makeup' => dropRows,
      _ => starRows,
    };

class PixelTrackIcon extends StatelessWidget {
  final String track;
  final double cell;
  final Color? color;
  const PixelTrackIcon(this.track, {super.key, this.cell = 3, this.color});

  @override
  Widget build(BuildContext context) =>
      PixelSprite(iconRowsFor(track), mono: color ?? pixelInk(context), cell: cell, gap: 0.08);
}

// ---------------------------------------------------------------
// Dot-matrix yazı
// ---------------------------------------------------------------
class _DotTextPainter extends CustomPainter {
  final String text;
  final double cell;
  final Color color;
  final Color? off; // sönük noktalar (flip-clock hissi)
  final bool round;
  _DotTextPainter(this.text, this.cell, this.color, this.off, this.round);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = !round ? false : true;
    final g = cell * 0.12;
    var ox = 0.0;
    for (final raw in text.split('')) {
      final glyph = _glyphs[raw.toUpperCase()] ?? _glyphs[' ']!;
      for (var y = 0; y < 7; y++) {
        for (var x = 0; x < 5; x++) {
          final on = glyph[y][x] == '1';
          if (!on && off == null) continue;
          paint.color = on ? color : off!;
          final r = Rect.fromLTWH(ox + x * cell + g / 2, y * cell + g / 2, cell - g, cell - g);
          canvas.drawRect(r, paint);
        }
      }
      ox += 6 * cell;
    }
  }

  @override
  bool shouldRepaint(_DotTextPainter o) => o.text != text || o.cell != cell || o.color != color || o.off != off;
}

class DotText extends StatelessWidget {
  final String text;
  final double cell;
  final Color? color;
  final bool showOff;
  const DotText(this.text, {super.key, this.cell = 4, this.color, this.showOff = false});

  @override
  Widget build(BuildContext context) {
    final c = color ?? pixelInk(context);
    return CustomPaint(
      size: Size(text.length * 6 * cell - cell, 7 * cell),
      painter: _DotTextPainter(text, cell, c, showOff ? pixelDim(context).withValues(alpha: 0.5) : null, false),
    );
  }
}

// ---------------------------------------------------------------
// Parçalı (segmentli) ilerleme çubuğu
// ---------------------------------------------------------------
class _BarPainter extends CustomPainter {
  final double value;
  final int segments;
  final Color on;
  final Color off;
  _BarPainter(this.value, this.segments, this.on, this.off);

  @override
  void paint(Canvas canvas, Size size) {
    final gap = 2.0;
    final w = (size.width - gap * (segments - 1)) / segments;
    final filled = (value.clamp(0, 1) * segments).floor();
    final paint = Paint()..isAntiAlias = false;
    for (var i = 0; i < segments; i++) {
      paint.color = i < filled ? on : off;
      canvas.drawRect(Rect.fromLTWH(i * (w + gap), 0, w, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_BarPainter o) => o.value != value || o.on != on || o.off != off || o.segments != segments;
}

class PixelBar extends StatelessWidget {
  final double value;
  final int segments;
  final double height;
  final Color? color;
  const PixelBar({super.key, required this.value, this.segments = 20, this.height = 10, this.color});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _BarPainter(value, segments, color ?? tomatoColor(context), pixelDim(context))),
      );
}

// ---------------------------------------------------------------
// Piksel çerçeveli küçük etiket (tarih vb.)
// ---------------------------------------------------------------
class _FramePainter extends CustomPainter {
  final Color color;
  final double px;
  _FramePainter(this.color, this.px);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..isAntiAlias = false;
    final w = size.width, h = size.height;
    // basamaklı köşeler: dört kenar + köşe pikselleri
    canvas.drawRect(Rect.fromLTWH(px * 2, 0, w - px * 4, px), p);
    canvas.drawRect(Rect.fromLTWH(px * 2, h - px, w - px * 4, px), p);
    canvas.drawRect(Rect.fromLTWH(0, px * 2, px, h - px * 4), p);
    canvas.drawRect(Rect.fromLTWH(w - px, px * 2, px, h - px * 4), p);
    for (final c in [
      [px, px],
      [w - 2 * px, px],
      [px, h - 2 * px],
      [w - 2 * px, h - 2 * px],
    ]) {
      canvas.drawRect(Rect.fromLTWH(c[0], c[1], px, px), p);
    }
  }

  @override
  bool shouldRepaint(_FramePainter o) => o.color != color;
}

class PixelTag extends StatelessWidget {
  final String text;
  final Color? color;
  const PixelTag(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? pixelInk(context);
    return CustomPaint(
      painter: _FramePainter(c, 2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(text, style: TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: c)),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Piksel onay kutusu (yuvarlak, TickTick esintili) + kutlama
// ---------------------------------------------------------------
class PixelCheck extends StatelessWidget {
  final bool done;
  final VoidCallback onTap;
  final double size;
  const PixelCheck({super.key, required this.done, required this.onTap, this.size = 30});

  @override
  Widget build(BuildContext context) {
    final green = doneGreen(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? green : Colors.transparent,
            border: Border.all(color: done ? green : subColor(context), width: 2),
          ),
          child: done
              ? Center(child: PixelSprite(checkRows, mono: Colors.white, cell: size / 9))
              : null,
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double t;
  _BurstPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final c = size.center(Offset.zero);
    final p = Paint()..isAntiAlias = false;
    const colors = [kTomato, kLeaf, kTomatoLight, Color(0xFFE6E6E6), kFlameYellow];
    for (var i = 0; i < 28; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final speed = 70 + rnd.nextDouble() * 150;
      final d = speed * Curves.easeOutCubic.transform(t);
      final grav = 90 * t * t;
      final s = 4.0 + rnd.nextInt(3) * 3;
      p.color = colors[i % colors.length].withValues(alpha: (1 - t * t).clamp(0, 1));
      final off = Offset(c.dx + math.cos(a) * d, c.dy + math.sin(a) * d + grav);
      canvas.drawRect(Rect.fromLTWH((off.dx / 4).floorToDouble() * 4, (off.dy / 4).floorToDouble() * 4, s, s), p);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter o) => o.t != t;
}

class _Celebration extends StatefulWidget {
  final String label;
  final VoidCallback onDone;
  const _Celebration({required this.label, required this.onDone});

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))
        ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _BurstPainter(t))),
              Align(
                alignment: Alignment(0, -0.1 - t * 0.35),
                child: Opacity(
                  opacity: (1 - t * t).clamp(0, 1),
                  child: Text(widget.label,
                      style: const TextStyle(
                          fontFamily: kPixelFont,
                          fontSize: 44,
                          color: kTomato,
                          shadows: [Shadow(color: Colors.black, offset: Offset(2, 2))])),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Ekranın ortasında kısa piksel kutlaması
void showPixelCelebration(BuildContext context, String label) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _Celebration(label: label, onDone: () => entry.remove()));
  overlay.insert(entry);
}

// Başlık yazı stili (piksel)
TextStyle pixelTitle(BuildContext context, {double size = 30, Color? color}) =>
    TextStyle(fontFamily: kPixelFont, fontSize: size, height: 1.0, color: color ?? Theme.of(context).colorScheme.onSurface);
