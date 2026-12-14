import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data_tracks.dart';
import 'packs_page.dart';
import 'pages_extra.dart';
import 'pixel.dart';
import 'state.dart';
import 'track_card.dart';
import 'weather.dart';
import 'widgets.dart';

// ===============================================================
// DALA ÖZEL ÖĞELER
// Dal değişince Bugün ekranının üstü tamamen değişir:
//   - başlık bandı (dal fotoğrafı + adı + "Değiştir")
//   - dala özel kart: Fitness = su + antrenman zamanlayıcısı,
//     Cilt = UV/nem + akşam maskesi + SPF onayı, Kişisel = Pomodoro + günün notu
// Günlük değerler cihazda tarihli anahtarlarla tutulur: water_, spf_, note_<yyyy-MM-dd>
// ===============================================================

String _today() => ymd(DateTime.now());

// Dal fotoğraflı başlık bandı
class TrackBanner extends StatelessWidget {
  const TrackBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = trackById(app.track);
    return ClipRRect(
      borderRadius: BorderRadius.circular(kRadius),
      child: SizedBox(
        height: 96,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(t.image, fit: BoxFit.cover, alignment: const Alignment(0, -0.2)),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.75), Colors.black.withValues(alpha: 0.15)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 44,
                    decoration: BoxDecoration(color: t.color, borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.name.toUpperCase(),
                            style: const TextStyle(fontFamily: kPixelFont, fontSize: 26, height: 1, color: Colors.white)),
                        const SizedBox(height: 4),
                        Text(t.desc,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white24,
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => showTrackSwitcher(context),
                    child: const Text('Değiştir'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dal değiştirme penceresi (Ayarlar'a gitmeden)
void showTrackSwitcher(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hangi dalı takip ediyorsun?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final t in tracks)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TrackPhotoCard(
                  track: t,
                  selected: app.track == t.id,
                  height: 96,
                  showDesc: true,
                  onTap: () {
                    Navigator.pop(c);
                    app.setTrack(t.id);
                    // Bu dalda hiç rutin yoksa doğrudan kütüphaneyi aç
                    if (app.routines.isEmpty) openPackLibrary(context);
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

// Dala özel kart
class TrackCard extends StatelessWidget {
  const TrackCard({super.key});

  @override
  Widget build(BuildContext context) {
    return switch (app.track) {
      'fitness' => const _FitnessCard(),
      'custom' => const _PersonalCard(),
      _ => const _SkinCard(),
    };
  }
}

Widget _cardShell(BuildContext context, {required String title, required List<Widget> children}) {
  final label = TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context));
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(kRadius),
      border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.45), width: 1.5),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(title, style: label), const SizedBox(height: 10), ...children],
    ),
  );
}

// ---------------------------------------------------------- FITNESS
class _FitnessCard extends StatefulWidget {
  const _FitnessCard();
  @override
  State<_FitnessCard> createState() => _FitnessCardState();
}

class _FitnessCardState extends State<_FitnessCard> {
  static const goal = 8;
  int get water => app.prefs.getInt('water_${_today()}') ?? 0;

  void _set(int v) {
    HapticFeedback.selectionClick();
    app.prefs.setInt('water_${_today()}', v.clamp(0, 12));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final w = water;
    return _cardShell(context, title: 'SU  ·  HEDEF $goal BARDAK', children: [
      Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < goal; i++)
                  GestureDetector(
                    onTap: () => _set(i < w ? i : i + 1),
                    child: Container(
                      width: 22,
                      height: 30,
                      decoration: BoxDecoration(
                        color: i < w ? const Color(0xFF3B9BE0) : Colors.transparent,
                        border: Border.all(color: i < w ? const Color(0xFF3B9BE0) : subColor(context), width: 2),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          DotText('$w/$goal', cell: 4, color: w >= goal ? doneGreen(context) : pixelInk(context)),
        ],
      ),
      const SizedBox(height: 4),
      Text('Bardağa dokun: içtiğin kadar dolsun.', style: TextStyle(fontSize: 12, color: subColor(context))),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: primary, side: BorderSide(color: primary)),
          onPressed: () => openFocusTimer(context, workout: true),
          icon: const Icon(Icons.timer_outlined),
          label: const Text('Antrenman zamanlayıcısı'),
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------- CİLT BAKIMI
class _SkinCard extends StatefulWidget {
  const _SkinCard();
  @override
  State<_SkinCard> createState() => _SkinCardState();
}

class _SkinCardState extends State<_SkinCard> {
  bool get spf => app.prefs.getBool('spf_${_today()}') ?? false;

  // Art arda SPF sürülen gün sayısı
  int get spfStreak {
    var d = DateTime.now();
    if (!(app.prefs.getBool('spf_${ymd(d)}') ?? false)) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while ((app.prefs.getBool('spf_${ymd(d)}') ?? false) && n < 365) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final w = app.weather;
    final primary = Theme.of(context).colorScheme.primary;
    final mask = w == null ? null : recommendedMask(w);
    final tip = w == null ? null : suggestionsFor('makeup', w).first;
    return _cardShell(context, title: 'CİLDİN BUGÜN', children: [
      if (w != null)
        Row(
          children: [
            _stat(context, 'UV', w.uv.toStringAsFixed(0)),
            const SizedBox(width: 18),
            _stat(context, 'NEM', '%${w.humidity}'),
            const SizedBox(width: 18),
            _stat(context, 'SICAKLIK', '${w.temp.round()}°'),
          ],
        ),
      if (tip != null) ...[
        const SizedBox(height: 10),
        Text(tip.text, style: const TextStyle(height: 1.35)),
      ],
      if (mask != null) ...[
        const SizedBox(height: 10),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MaskDetailPage(mask: mask))),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(Icons.spa, color: primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Bu akşamın maskesi: ${mask.name}', style: const TextStyle(fontWeight: FontWeight.w600))),
                Icon(Icons.chevron_right, color: subColor(context)),
              ],
            ),
          ),
        ),
      ],
      const SizedBox(height: 6),
      Row(
        children: [
          PixelCheck(
            done: spf,
            size: 28,
            onTap: () {
              HapticFeedback.selectionClick();
              app.prefs.setBool('spf_${_today()}', !spf);
              setState(() {});
            },
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(spf ? 'Bugün SPF sürdüm' : 'Bugün SPF sürdün mü?', style: const TextStyle(fontWeight: FontWeight.w600))),
          if (spfStreak > 0)
            Text('$spfStreak gün', style: TextStyle(fontFamily: kPixelFont, fontSize: 20, color: doneGreen(context))),
        ],
      ),
    ]);
  }

  Widget _stat(BuildContext context, String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontFamily: kPixelFont, fontSize: 15, color: subColor(context))),
          Text(value, style: TextStyle(fontFamily: kPixelFont, fontSize: 26, height: 1, color: pixelInk(context))),
        ],
      );
}

// ---------------------------------------------------------- KİŞİSEL
class _PersonalCard extends StatefulWidget {
  const _PersonalCard();
  @override
  State<_PersonalCard> createState() => _PersonalCardState();
}

class _PersonalCardState extends State<_PersonalCard> {
  late final TextEditingController _note = TextEditingController(text: app.prefs.getString('note_${_today()}') ?? '');

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return _cardShell(context, title: 'ODAK  ·  GÜNÜN NOTU', children: [
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => openFocusTimer(context, workout: false),
          icon: const Icon(Icons.timer_outlined),
          label: const Text('Pomodoro başlat (25 dk)'),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _note,
        maxLines: 2,
        minLines: 1,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (v) => app.prefs.setString('note_${_today()}', v),
        decoration: InputDecoration(
          hintText: 'Bugün için bir not ya da niyet…',
          isDense: true,
          prefixIcon: Icon(Icons.edit_note, color: primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------- ZAMANLAYICI
void openFocusTimer(BuildContext context, {required bool workout}) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => FocusTimerPage(workout: workout)));
}

// Dot-matrix geri sayım: Fitness'ta antrenman süreleri, Kişisel'de Pomodoro
class FocusTimerPage extends StatefulWidget {
  final bool workout;
  const FocusTimerPage({super.key, required this.workout});

  @override
  State<FocusTimerPage> createState() => _FocusTimerPageState();
}

class _FocusTimerPageState extends State<FocusTimerPage> {
  late final List<(String, int)> presets = widget.workout
      ? const [('1 DK', 60), ('5 DK', 300), ('10 DK', 600), ('20 DK', 1200)]
      : const [('ODAK 25', 1500), ('MOLA 5', 300), ('UZUN MOLA 15', 900)];
  late int total = presets.first.$2;
  late int left = total;
  Timer? _t;

  bool get running => _t != null;

  void _start() {
    if (left == 0) left = total;
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => left--);
      if (left <= 0) {
        _stop();
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.workout ? 'Süre doldu, harika iş!' : 'Süre doldu, mola zamanı!')),
        );
      }
    });
    setState(() {});
  }

  void _stop() {
    _t?.cancel();
    _t = null;
    setState(() {});
  }

  void _pick(int s) {
    _stop();
    setState(() {
      total = s;
      left = s;
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mm = (left ~/ 60).toString().padLeft(2, '0');
    final ss = (left % 60).toString().padLeft(2, '0');
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: Text(widget.workout ? 'Antrenman Zamanlayıcısı' : 'Pomodoro')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final p in presets)
                    ChoiceChip(label: Text(p.$1), selected: total == p.$2, onSelected: (_) => _pick(p.$2)),
                ],
              ),
              const Spacer(),
              Center(child: DotText('$mm:$ss', cell: 11, color: left == 0 ? doneGreen(context) : pixelInk(context), showOff: true)),
              const SizedBox(height: 24),
              PixelBar(value: total == 0 ? 0 : 1 - left / total, segments: 24, height: 10, color: primary),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pick(total),
                      child: const Text('Sıfırla'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      onPressed: running ? _stop : _start,
                      child: Text(running ? 'Duraklat' : 'Başlat', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
