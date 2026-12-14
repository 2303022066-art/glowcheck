import 'package:flutter/material.dart';
import 'data_packs.dart';
import 'data_tracks.dart';
import 'state.dart';
import 'widgets.dart';

void openPackLibrary(BuildContext context) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => const PackLibraryPage()));
}

// Rutin Kütüphanesi: seçili dalın hazır paketlerini ekle / kaldır
class PackLibraryPage extends StatelessWidget {
  const PackLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final t = trackById(app.track);
        final packs = packsFor(t.id);
        return Scaffold(
          appBar: AppBar(title: const Text('Rutin Kütüphanesi')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text('${t.name} için hazır paketler. Eklediğin paketin rutinleri hemen Bugün ekranına gelir; '
                  'istediğin rutini sonra düzenleyebilir ya da silebilirsin.',
                  style: TextStyle(color: subColor(context))),
              const SizedBox(height: 16),
              for (final p in packs) _PackTile(pack: p),
            ],
          ),
        );
      },
    );
  }
}

class _PackTile extends StatelessWidget {
  final RoutinePack pack;
  const _PackTile({required this.pack});

  @override
  Widget build(BuildContext context) {
    final on = app.isInstalled(pack.id);
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: on ? primary : Theme.of(context).dividerColor, width: on ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: primary.withValues(alpha: 0.15),
                  child: Icon(pack.icon, color: primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pack.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(pack.desc, style: TextStyle(color: subColor(context), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final r in pack.routines)
              Padding(
                padding: const EdgeInsets.only(left: 52, bottom: 2),
                child: Text(
                  '${(r.hour).toString().padLeft(2, '0')}:${(r.minute).toString().padLeft(2, '0')}  ${r.name} · ${r.steps.length} adım',
                  style: TextStyle(fontSize: 13, color: subColor(context)),
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: on
                  ? OutlinedButton.icon(
                      onPressed: () => app.uninstallPack(pack.id),
                      icon: const Icon(Icons.remove_circle_outline),
                      label: const Text('Kaldır'),
                    )
                  : FilledButton.icon(
                      onPressed: () => app.installPack(pack.id),
                      icon: const Icon(Icons.add),
                      label: const Text('Ekle'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
