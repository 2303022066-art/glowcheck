import 'package:flutter/material.dart';
import 'actions.dart';
import 'data_tracks.dart';
import 'models.dart';
import 'packs_page.dart';
import 'pages_extra.dart';
import 'pixel.dart';
import 'state.dart';
import 'widgets.dart';

void openRoutine(BuildContext context, Routine r) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => RoutineDetailPage(routine: r)));
}

void openEditor(BuildContext context, [Routine? r]) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => RoutineEditorPage(routine: r)));
}

// Silme onayı (önerilen rutinler "Önerilenlere dön" ile geri getirilebilir)
Future<bool> confirmDelete(BuildContext context, Routine r) async {
  final suggested = app.isSuggested(r);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('“${r.name}” silinsin mi?'),
      content: Text(suggested
          ? 'Bu, uygulamanın önerdiği bir rutin. Rutinler sekmesindeki “Önerilenlere dön” ile geri getirebilirsin.'
          : 'Bu rutin ve adımları silinecek.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sil')),
      ],
    ),
  );
  if (ok == true) app.deleteCustom(r);
  return ok == true;
}

Future<void> confirmRestore(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Önerilen rutinlere dönülsün mü?'),
      content: const Text(
          'Sildiğin önerilen rutinler geri gelir, değiştirdiklerin ilk haline döner. Kendi eklediğin rutinler kalır.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Geri getir')),
      ],
    ),
  );
  if (ok == true) app.restoreDefaults();
}

// Rutine uzun basınca: düzenle / saat / sil
void showRoutineMenu(BuildContext context, Routine r) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(app.isSuggested(r) ? 'Önerilen rutin' : 'Senin rutinin'),
          ),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Düzenle (ad, saat, adımlar)'),
            onTap: () {
              Navigator.pop(c);
              openEditor(context, r);
            },
          ),
          ListTile(
            leading: const Icon(Icons.alarm),
            title: const Text('Saatini değiştir'),
            trailing: Text(app.timeText(r)),
            onTap: () {
              Navigator.pop(c);
              pickTime(context, r);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Sil'),
            onTap: () {
              Navigator.pop(c);
              confirmDelete(context, r);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

Future<void> pickTime(BuildContext context, Routine r) async {
  final t = await showTimePicker(context: context, initialTime: app.timeOf(r));
  if (t != null) app.setTime(r, t);
}

// ===============================================================
// RUTİNLER SEKMESİ
// ===============================================================
class RoutinesPage extends StatelessWidget {
  const RoutinesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final t = trackById(app.track);
        final list = app.routines;
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => openEditor(context),
            icon: const Icon(Icons.add),
            label: const Text('Yeni rutin'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              Text(t.name.toUpperCase(), style: pixelTitle(context, size: 34)),
              const SizedBox(height: 4),
              Text(t.desc, style: TextStyle(color: subColor(context))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => openPackLibrary(context),
                  icon: const Icon(Icons.library_add),
                  label: const Text('Rutin Kütüphanesi: hazır paket ekle'),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text('Rutine uzun bas: düzenle ya da sil.',
                        style: TextStyle(color: subColor(context), fontSize: 12)),
                  ),
                  if (app.canRestoreDefaults)
                    TextButton.icon(
                      onPressed: () => confirmRestore(context),
                      icon: const Icon(Icons.restore, size: 18),
                      label: const Text('Önerilenlere dön'),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (list.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.checklist, size: 40, color: subColor(context)),
                        const SizedBox(height: 10),
                        const Text('Henüz rutinin yok', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('“Yeni rutin” ile ilkini oluştur.', style: TextStyle(color: subColor(context))),
                      ],
                    ),
                  ),
                ),
              ...list.map((r) => _card(context, r, t)),
              if (app.track == 'makeup') ...[
                const SizedBox(height: 14),
                const Text('Keşfet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _linkCard(context, Icons.spa, 'Evde Maskeler', 'Tarifler ve “Elimde ne var?”', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(appBar: AppBar(title: const Text('Evde Maskeler')), body: const MasksPage()),
                    ),
                  );
                }),
                const SizedBox(height: 10),
                _linkCard(context, Icons.face, 'Cilt Tipine Özel', 'Ürün ve bakım önerileri', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(appBar: AppBar(title: const Text('Cildine Özel')), body: const SkinPage()),
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
    );
  }

  // TickTick tarzı sade satır: piksel ikon, ad, saat, onay kutusu
  Widget _card(BuildContext context, Routine r, Track t) {
    final c = r.isDone ? doneGreen(context) : tomatoColor(context);
    return InkWell(
      onTap: () => openRoutine(context, r),
      onLongPress: () => showRoutineMenu(context, r),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))),
        child: Row(
          children: [
            SizedBox(width: 40, child: Center(child: PixelTrackIcon(r.track, cell: 3, color: c))),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          decoration: r.isDone ? TextDecoration.lineThrough : null,
                          color: r.isDone ? subColor(context) : null)),
                  Text('${app.timeText(r)} · ${r.doneCount}/${r.steps.length} adım',
                      style: TextStyle(color: subColor(context), fontSize: 13)),
                ],
              ),
            ),
            CheckCircle(done: r.isDone, onTap: () => toggleRoutine(context, r)),
          ],
        ),
      ),
    );
  }

  Widget _linkCard(BuildContext context, IconData icon, String title, String sub, VoidCallback onTap) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(backgroundColor: kAccent.withValues(alpha: 0.2), child: Icon(icon, color: kAccent)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// ===============================================================
// RUTİN DETAYI
// ===============================================================
class RoutineDetailPage extends StatelessWidget {
  final Routine routine;
  const RoutineDetailPage({super.key, required this.routine});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        // Düzenlenince rutin nesnesi yenilenir: güncel halini id ile bul
        final r = app.allRoutines.firstWhere((x) => x.id == routine.id, orElse: () => routine);
        final done = r.isDone;
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Düzenle',
                icon: const Icon(Icons.edit),
                onPressed: () => openEditor(context, r),
              ),
              IconButton(
                tooltip: 'Sil',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await confirmDelete(context, r) && context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: done ? Theme.of(context).colorScheme.surfaceContainerHighest : null,
                    foregroundColor: done ? Theme.of(context).colorScheme.onSurface : null,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  ),
                  onPressed: () => toggleRoutine(context, r),
                  child: Text(done ? '✓ Tamamlandı (geri almak için dokun)' : '✓  Hepsini yaptım',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 260,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GlowImage(path: r.image, icon: r.icon, height: 260),
                    const DarkOverlay(),
                    Positioned(
                      left: 20,
                      bottom: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('${app.timeText(r)} · ${r.subtitle}', style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (r.intro.isNotEmpty) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(r.icon, color: kSand),
                              const SizedBox(width: 12),
                              Expanded(child: Text(r.intro, style: const TextStyle(height: 1.4))),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Adımlar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        Text('${r.doneCount}/${r.steps.length}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: r.steps.isEmpty ? 0 : r.doneCount / r.steps.length,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    const SizedBox(height: 6),
                    Text('Daireye dokun = yaptım. Detay için adımı aç.',
                        style: TextStyle(fontSize: 12, color: subColor(context))),
                    const SizedBox(height: 12),
                    ...r.steps.asMap().entries.map((e) => _stepCard(context, r, e.key, e.value)),
                    if (done)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: doneGreen(context), borderRadius: BorderRadius.circular(22)),
                        child: Row(
                          children: [
                            const Icon(Icons.celebration, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(child: Text(r.motivation, style: const TextStyle(color: Colors.white))),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stepCard(BuildContext context, Routine r, int index, RoutineStep step) {
    final hasDetail = step.how.isNotEmpty || step.benefit.isNotEmpty || step.products.isNotEmpty;
    final title = Text(
      '${index + 1}. ${step.title}',
      style: TextStyle(fontWeight: FontWeight.bold, decoration: step.done ? TextDecoration.lineThrough : null),
    );
    final leading = CheckCircle(done: step.done, onTap: () => toggleStepUi(context, r, index), size: 34);
    final subtitle = step.duration.isEmpty
        ? null
        : Text('⏱ ${step.duration}', style: TextStyle(fontSize: 12, color: subColor(context)));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: !hasDetail
          ? ListTile(leading: leading, title: title, subtitle: subtitle, onTap: () => toggleStepUi(context, r, index))
          : ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              leading: leading,
              title: title,
              subtitle: subtitle,
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (step.image.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: GlowImage(path: step.image, icon: step.icon, height: 160),
                    ),
                  ),
                if (step.how.isNotEmpty)
                  InfoRow(icon: Icons.help_outline, label: 'Nasıl yapılır?', text: step.how),
                if (step.temp.isNotEmpty)
                  InfoRow(icon: Icons.thermostat, label: 'Sıcaklık', text: step.temp, color: kSand),
                if (step.duration.isNotEmpty)
                  InfoRow(icon: Icons.timer, label: 'Süre', text: step.duration, color: kAccent),
                if (step.benefit.isNotEmpty)
                  InfoRow(icon: Icons.favorite, label: 'Faydası', text: step.benefit, color: kSand),
                if (step.products.isNotEmpty) ...[
                  const Text('Ürün alternatifleri', style: TextStyle(fontWeight: FontWeight.bold, color: kSand)),
                  const SizedBox(height: 6),
                  ...step.products.map(
                    (p) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.shopping_bag_outlined, size: 16),
                          const SizedBox(width: 8),
                          Expanded(child: Text(p)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (step.motivation.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(12)),
                    child: Text(step.motivation, style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.white)),
                  ),
              ],
            ),
    );
  }
}

// ===============================================================
// KİŞİSEL RUTİN EDİTÖRÜ
// ===============================================================
class RoutineEditorPage extends StatefulWidget {
  final Routine? routine;
  const RoutineEditorPage({super.key, this.routine});

  @override
  State<RoutineEditorPage> createState() => _RoutineEditorPageState();
}

class _RoutineEditorPageState extends State<RoutineEditorPage> {
  late final TextEditingController _name;
  late TimeOfDay _time;
  final List<TextEditingController> _steps = [];

  @override
  void initState() {
    super.initState();
    final r = widget.routine;
    _name = TextEditingController(text: r?.name ?? '');
    _time = r == null ? const TimeOfDay(hour: 9, minute: 0) : app.timeOf(r);
    for (final s in r?.steps ?? <RoutineStep>[]) {
      _steps.add(TextEditingController(text: s.title));
    }
    if (_steps.isEmpty) _steps.add(TextEditingController());
  }

  @override
  void dispose() {
    _name.dispose();
    for (final c in _steps) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final steps = _steps.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
    if (name.isEmpty || steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bir ad ve en az bir adım gir')),
      );
      return;
    }
    if (widget.routine == null) {
      app.addCustom(name, _time, steps);
    } else {
      app.updateCustom(widget.routine!, name, _time, steps);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine == null ? 'Yeni rutin' : 'Rutini düzenle'),
        actions: [TextButton(onPressed: _save, child: const Text('Kaydet'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              widget.routine == null
                  ? '${trackById(app.track).name} rutinlerine eklenecek.'
                  : (app.isSuggested(widget.routine!)
                      ? 'Önerilen rutini kendine göre değiştiriyorsun. İstersen sonra “Önerilenlere dön” ile geri alabilirsin.'
                      : 'Kendi rutinini düzenliyorsun.'),
              style: TextStyle(color: subColor(context)),
            ),
          ),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Rutin adı', hintText: 'Örn. Sabah işleri', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.alarm),
              title: const Text('Hatırlatma saati'),
              trailing: Text(_time.format(context), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: _time);
                if (t != null) setState(() => _time = t);
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text('Adımlar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _steps[i],
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(hintText: '${i + 1}. adım', border: const OutlineInputBorder()),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _steps.length == 1
                        ? null
                        : () => setState(() {
                              _steps.removeAt(i).dispose();
                            }),
                  ),
                ],
              ),
            ),
          TextButton.icon(
            onPressed: () => setState(() => _steps.add(TextEditingController())),
            icon: const Icon(Icons.add),
            label: const Text('Adım ekle'),
          ),
        ],
      ),
    );
  }
}
