import 'package:flutter/material.dart';
import 'actions.dart';
import 'game.dart';
import 'pixel.dart';
import 'state.dart';
import 'stats_page.dart';
import 'today_page.dart';
import 'widgets.dart';

const _days = ['PZT', 'SAL', 'CAR', 'PER', 'CUM', 'CMT', 'PAZ'];

// Takip: seviye, seri, haftalık özet, rozetler
class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final days = app.lastDays;
        final routines = app.routines;
        final total = routines.length;
        final streak = app.streak;
        final weekDone = app.weekDoneTotal;
        final weekMax = total * 7;
        final ink = pixelInk(context);
        final label = TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context));

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                Text('TAKİP', style: pixelTitle(context, size: 34)),
                const Spacer(),
                PixelTag(dateTag()),
              ],
            ),
            const SizedBox(height: 16),
            // Seviye kartı
            _card(
              context,
              Row(
                children: [
                  const PixelTomato(cell: 5),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('SEV', style: label),
                            const SizedBox(width: 8),
                            DotText('${app.level}', cell: 5, color: tomatoColor(context)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(levelTitle(app.level),
                            style: TextStyle(fontFamily: kPixelFont, fontSize: 22, height: 1, color: ink)),
                        const SizedBox(height: 10),
                        PixelBar(value: app.levelXp / app.levelNeed, segments: 16, height: 8),
                        const SizedBox(height: 6),
                        Text('${xpLabel()} · sonraki seviyeye', style: label),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _card(
                    context,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SERİ', style: label),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Opacity(opacity: streak > 0 ? 1 : 0.35, child: const PixelFlame(cell: 4)),
                            const SizedBox(width: 8),
                            DotText('$streak', cell: 5, color: ink),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('gün · en iyi ${app.bestStreak}', style: label),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _card(
                    context,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('BU HAFTA', style: label),
                        const SizedBox(height: 8),
                        DotText('$weekDone/$weekMax', cell: weekMax > 99 ? 3 : 4, color: ink),
                        const SizedBox(height: 6),
                        Text('onay', style: label),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SON 7 GÜN', style: label),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [for (final d in days) _dayCol(context, d, total)],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const _Sections(),
            const SizedBox(height: 16),
            _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('ROZETLER', style: label),
                      const Spacer(),
                      Text('${app.badges.where((b) => b.unlocked).length}/${app.badges.length}', style: label),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Sabit satır yüksekliği: oran yüzünden taşma/kayma olmasın
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 8,
                      mainAxisExtent: 96,
                    ),
                    itemCount: app.badges.length,
                    itemBuilder: (context, i) => _badge(context, app.badges[i]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(_message(streak), textAlign: TextAlign.center, style: TextStyle(color: subColor(context))),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: gameCardColor(context),
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.black12),
        ),
        child: child,
      );

  Widget _badge(BuildContext context, GameBadge b) {
    final on = b.unlocked;
    final rows = switch (b.icon) {
      'flame' => flameRows,
      'tomato' => tomatoRows,
      'star' => starRows,
      'trophy' => trophyRows,
      _ => checkRows,
    };
    Widget art;
    if (!on) {
      art = PixelSprite(lockRows, mono: pixelDim(context), cell: 3.5);
    } else if (b.icon == 'flame') {
      art = const PixelFlame(cell: 3.5);
    } else if (b.icon == 'tomato') {
      art = const PixelTomato(cell: 2.6);
    } else {
      art = PixelSprite(rows, mono: b.icon == 'check' ? doneGreen(context) : tomatoColor(context), cell: 4);
    }
    return Column(
      children: [
        Container(
          width: 56,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: on ? pixelInk(context).withValues(alpha: 0.5) : pixelDim(context), width: 2),
          ),
          child: art,
        ),
        const SizedBox(height: 6),
        Text(b.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontFamily: kPixelFont,
                fontSize: 16,
                height: 1,
                color: on ? pixelInk(context) : subColor(context).withValues(alpha: 0.7))),
      ],
    );
  }

  String _message(int streak) {
    if (streak == 0) return 'Bugün tek bir dokunuşla seriyi başlatabilirsin';
    if (streak < 3) return 'Güzel başlangıç! Seriyi bozma';
    if (streak < 7) return 'Alışkanlık oluşuyor, devam!';
    return 'Efsane gidiyorsun, $streak gündür aralıksız!';
  }

  Widget _dayCol(BuildContext context, DateTime d, int total) {
    final done = app.doneCountOn(d);
    final isToday = ymd(d) == ymd(DateTime.now());
    final full = total > 0 && done == total;
    // 4 parçalı dikey çubuk
    final fill = total == 0 ? 0 : (done / total * 4).ceil();
    return Column(
      children: [
        SizedBox(
          width: 28,
          height: 60,
          child: Column(
            children: [
              for (var i = 3; i >= 0; i--)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 3),
                    color: i < fill
                        ? (full ? doneGreen(context) : tomatoColor(context))
                        : pixelDim(context),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(_days[d.weekday - 1],
            style: TextStyle(
                fontFamily: kPixelFont,
                fontSize: 17,
                height: 1,
                color: isToday ? tomatoColor(context) : subColor(context))),
      ],
    );
  }
}

// Takvim / Grafikler / Analiz bölmeleri (seçili sekme ve dönem burada tutulur)
class _Sections extends StatefulWidget {
  const _Sections();

  @override
  State<_Sections> createState() => _SectionsState();
}

class _SectionsState extends State<_Sections> {
  int _tab = 0;
  int _period = 30; // 30 | 90 | 180 gün

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelTabs(labels: const ['TAKVİM', 'GRAFİK', 'ANALİZ'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
        const SizedBox(height: 12),
        switch (_tab) {
          0 => const CalendarSection(),
          1 => ChartsSection(period: _period, onPeriod: (p) => setState(() => _period = p)),
          _ => AnalysisSection(period: _period, onPeriod: (p) => setState(() => _period = p)),
        },
      ],
    );
  }
}
