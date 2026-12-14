import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../game.dart';
import '../pixel.dart';
import '../widgets.dart';
import 'frames.dart';
import 'models.dart';
import 'social_state.dart';

// Hafta sonu kazanan kutlaması (piksel konfeti + kupa).
// DEMO: bu ekran ve yerel bildirim yalnızca bu cihazda gösterilir.
// "İki kişinin ekranında" kutlama için kazananı sunucunun tüm katılımcılara
// göndermesi (push) gerekir; SocialRepository sunucuya bağlanınca eklenecek.
class WinnerCelebrationPage extends StatefulWidget {
  final Challenge challenge;
  final bool replay;
  const WinnerCelebrationPage({super.key, required this.challenge, this.replay = false});

  @override
  State<WinnerCelebrationPage> createState() => _WinnerCelebrationPageState();
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  _ConfettiPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(11);
    final p = Paint()..isAntiAlias = false;
    const colors = [kTomato, kLeaf, kTomatoLight, Color(0xFFE6E6E6), kFlameYellow, Color(0xFF5FE3F5)];
    for (var i = 0; i < 48; i++) {
      final x = rnd.nextDouble() * size.width;
      final speed = 0.6 + rnd.nextDouble() * 0.9;
      final phase = rnd.nextDouble();
      final s = 4.0 + rnd.nextInt(3) * 3;
      final y = ((t * speed + phase) % 1.0) * (size.height + 40) - 20;
      final sway = math.sin((t * 6 + i) * 1.3) * 10;
      p.color = colors[i % colors.length];
      canvas.drawRect(
          Rect.fromLTWH(((x + sway) / 4).floorToDouble() * 4, (y / 4).floorToDouble() * 4, s, s), p);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.t != t;
}

class _WinnerCelebrationPageState extends State<WinnerCelebrationPage> with TickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  late final AnimationController _pop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void dispose() {
    _loop.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.challenge.result!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = pixelInk(context);
    final sub = subColor(context);
    final winners = r.winners;
    final noWinner = winners.isEmpty;
    final iWon = r.iWon;
    final gold = dark ? kFlameYellow : const Color(0xFFC98A00);
    final scale = CurvedAnimation(parent: _pop, curve: Curves.elasticOut);
    final top = r.standings.take(5).toList();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _loop,
              builder: (_, _) => CustomPaint(painter: _ConfettiPainter(_loop.value)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.challenge.title.toUpperCase(),
                        textAlign: TextAlign.center, style: TextStyle(fontFamily: kPixelFont, fontSize: 22, color: sub)),
                    const SizedBox(height: 18),
                    ScaleTransition(
                      scale: scale,
                      child: PixelSprite(trophyRows, mono: noWinner ? sub : gold, cell: 12, gap: 0.08),
                    ),
                    const SizedBox(height: 18),
                    Text(noWinner ? 'KAZANAN YOK' : (winners.length > 1 ? 'KAZANANLAR' : 'KAZANAN'),
                        style: pixelTitle(context, size: 40, color: noWinner ? ink : tomatoColor(context))),
                    const SizedBox(height: 16),
                    if (!noWinner)
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 18,
                        runSpacing: 12,
                        children: [
                          for (final w in winners)
                            Column(
                              children: [
                                FramedAvatar(
                                  name: w.name,
                                  level: levelOf(w.xp),
                                  size: winners.length > 1 ? 88 : 120,
                                  style: w.isMe ? social.avatarStyle : 'letter',
                                ),
                                const SizedBox(height: 8),
                                Text(w.isMe ? '${w.name} (Sen)' : w.name,
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 2),
                                DotText('${w.points}', cell: 4, color: gold),
                                const SizedBox(height: 2),
                                Text('PUAN', style: TextStyle(fontFamily: kPixelFont, fontSize: 18, color: sub)),
                              ],
                            ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    Text(
                      noWinner
                          ? 'Kimse puan toplayamadı. Gelecek hafta yeniden!'
                          : iWon
                              ? 'Tebrikler, haftanın şampiyonu sensin!'
                              : 'Bu sefer olmadı, gelecek hafta senin olabilir!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    if (r.xpGained > 0) ...[
                      const SizedBox(height: 14),
                      PixelTag('+${r.xpGained} XP', color: doneGreen(context)),
                      const SizedBox(height: 4),
                      Text(iWon ? 'Katılım + kazanan ödülü' : 'Katılım ödülü',
                          style: TextStyle(fontSize: 12, color: sub)),
                    ],
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardColor(context),
                        borderRadius: BorderRadius.circular(kRadius),
                        border: Border.all(color: dark ? Colors.white10 : Colors.black12),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < top.length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 24,
                                    child: Text('${i + 1}', style: TextStyle(fontFamily: kPixelFont, fontSize: 24, color: i == 0 ? gold : sub)),
                                  ),
                                  FramedAvatar(
                                      name: top[i].name,
                                      level: levelOf(top[i].xp),
                                      size: 32,
                                      style: top[i].isMe ? social.avatarStyle : 'letter'),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(top[i].isMe ? '${top[i].name} (Sen)' : top[i].name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                  Text('${top[i].points} p', style: TextStyle(fontFamily: kPixelFont, fontSize: 22, color: ink)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Demo: arkadaşların ilerlemesi cihazda taklit edilir. Kutlama ve bildirim yalnızca bu cihazda gösterilir.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: sub),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(widget.replay ? 'KAPAT' : 'HARİKA!',
                            style: const TextStyle(fontSize: 16, letterSpacing: 2, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
