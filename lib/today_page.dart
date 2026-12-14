import 'package:flutter/material.dart';
import 'actions.dart';
import 'models.dart';
import 'packs_page.dart';
import 'pixel.dart';
import 'track_extras.dart';
import 'routines_page.dart';
import 'social/profile_page.dart';
import 'social/social_widgets.dart';
import 'state.dart';
import 'weather.dart';
import 'widgets.dart';

const _dayAbbr = ['PZT', 'SAL', 'CAR', 'PER', 'CUM', 'CMT', 'PAZ'];

String dateTag([DateTime? d]) {
  final n = d ?? DateTime.now();
  return '${_dayAbbr[n.weekday - 1]} ${n.day.toString().padLeft(2, '0')}/${n.month.toString().padLeft(2, '0')}';
}

// Oyun kartı rengi: flip-clock hissi (karanlıkta koyu gri, aydınlıkta beyaz)
Color gameCardColor(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? const Color(0xFF1C1C1C) : Colors.white;

// Bugün: TickTick gibi sade görev listesi + üstte piksel oyun kartı
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final routines = app.routines;
        final pending = routines.where((r) => !r.isDone).toList();
        final done = routines.where((r) => r.isDone).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                const BrandLogo(size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${greeting()}, ${app.userName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                      Text('${app.doneToday}/${app.totalToday} rutin tamam', style: TextStyle(color: subColor(context), fontSize: 13)),
                    ],
                  ),
                ),
                PixelTag(dateTag()),
                const SizedBox(width: 10),
                // Çerçeveli avatar: dokununca profil
                GestureDetector(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfilePage())),
                  child: const MyAvatar(size: 44),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TrackBanner(key: ValueKey('banner-${app.track}')),
            const SizedBox(height: 12),
            _gameCard(context),
            const SizedBox(height: 12),
            TrackCard(key: ValueKey('card-${app.track}')),
            const SizedBox(height: 12),
            // Cilt dalında hava bilgisi dala özel kartın içinde
            if (app.track != 'makeup') _weatherCard(context),
            if (routines.isEmpty) _emptyState(context),
            if (pending.isNotEmpty) ...[
              _section(context, 'SIRADA', pending.length),
              for (final r in pending) _row(context, r),
            ],
            if (routines.isNotEmpty && pending.isEmpty) _allDone(context),
            if (done.isNotEmpty) ...[
              _section(context, 'TAMAMLANDI', done.length),
              for (final r in done) _row(context, r),
            ],
          ],
        );
      },
    );
  }

  Widget _section(BuildContext context, String t, int n) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 22, 0, 4),
        child: Text('$t  $n',
            style: TextStyle(fontFamily: kPixelFont, fontSize: 22, height: 1, color: subColor(context))),
      );

  // Flip-clock kartı: ilerleme (dot-matrix), seri (piksel ateş), seviye çubuğu
  Widget _gameCard(BuildContext context) {
    final total = app.totalToday;
    final done = app.doneToday;
    final streak = app.streak;
    final ink = pixelInk(context);
    final label = TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context));
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: gameCardColor(context),
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BUGÜN', style: label),
                  const SizedBox(height: 6),
                  DotText('$done/$total',
                      cell: 6, color: done == total && total > 0 ? doneGreen(context) : ink, showOff: true),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('SERİ', style: label),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Opacity(opacity: streak > 0 ? 1 : 0.35, child: const PixelFlame(cell: 4.5)),
                      const SizedBox(width: 8),
                      DotText('$streak', cell: 6, color: ink),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(levelName(), style: TextStyle(fontFamily: kPixelFont, fontSize: 20, height: 1, color: ink)),
              const Spacer(),
              Text(xpLabel(), style: label),
            ],
          ),
          const SizedBox(height: 8),
          PixelBar(value: app.levelXp / app.levelNeed, segments: 24, height: 10),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          children: [
            const PixelTomato(cell: 5, check: false),
            const SizedBox(height: 12),
            const Text('İlk rutinini oluştur', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Adını ve saatini sen belirle, geri kalanı tek dokunuş.',
                textAlign: TextAlign.center, style: TextStyle(color: subColor(context))),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => openPackLibrary(context),
              icon: const Icon(Icons.library_add),
              label: const Text('Hazır paket seç'),
            ),
            TextButton(onPressed: () => openEditor(context), child: const Text('+ Kendi rutinini ekle')),
          ],
        ),
      );

  Widget _allDone(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Row(
          children: [
            const PixelTomato(cell: 3),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Bugün tamam! Yarın görüşürüz.',
                  style: TextStyle(fontWeight: FontWeight.w700, color: doneGreen(context))),
            ),
          ],
        ),
      );

  // Hava durumu: küçük bir satır + öneri (ayrı sekme yok)
  Widget _weatherCard(BuildContext context) {
    final w = app.weather;
    if (w == null) {
      if (app.weatherFailed) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TextButton.icon(
            onPressed: () => app.refreshWeather(force: true),
            icon: const Icon(Icons.cloud_off, size: 18),
            label: const Text('Hava önerisi alınamadı, tekrar dene'),
          ),
        );
      }
      return const SizedBox.shrink();
    }
    final tips = suggestionsFor(app.track, w);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(weatherIcon(w.code), color: kSand, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${w.temp.round()}° · ${weatherText(w.code)} · ${app.placeLabel}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: subColor(context), fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...tips.map((s) => InfoRow(icon: s.icon, label: s.title, text: s.text, color: kAccent)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Routine r) {
    final due = !r.isDone && app.isDue(r);
    return InkWell(
      onTap: () => openRoutine(context, r),
      child: Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            PixelCheck(done: r.isDone, size: 28, onTap: () => toggleRoutine(context, r)),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: r.isDone ? subColor(context) : null,
                      decoration: r.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text('${r.doneCount}/${r.steps.length} adım',
                      style: TextStyle(color: subColor(context), fontSize: 12)),
                ],
              ),
            ),
            Text(app.timeText(r),
                style: TextStyle(
                    fontFamily: kPixelFont,
                    fontSize: 22,
                    color: due ? tomatoColor(context) : subColor(context))),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}
