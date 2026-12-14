import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'data_tracks.dart';
import 'routines_page.dart';
import 'pixel.dart';
import 'state.dart';
import 'stats.dart';
import 'track_card.dart';
import 'weather.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _editName(BuildContext context) async {
    final c = TextEditingController(text: app.userName);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Adın'),
        content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.words),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Kaydet')),
        ],
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) app.setName(c.text);
    c.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final messenger = ScaffoldMessenger.of(context);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text('AYARLAR', style: pixelTitle(context, size: 34)),
            const SizedBox(height: 16),

            _section('Profil'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Adın'),
                subtitle: Text(app.userName),
                trailing: const Icon(Icons.edit, size: 18),
                onTap: () => _editName(context),
              ),
            ),

            _section('Görünüm'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Sistem')),
                      ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Aydınlık')),
                      ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Karanlık')),
                    ],
                    selected: {app.themeMode},
                    onSelectionChanged: (s) => app.setTheme(s.first),
                  ),
                ),
              ),
            ),

            _section('Rutin türü'),
            Row(
              children: [
                for (final t in tracks) ...[
                  if (t != tracks.first) const SizedBox(width: 10),
                  Expanded(
                    child: TrackPhotoCard(
                      track: t,
                      selected: app.track == t.id,
                      height: 170,
                      onTap: () => app.setTrack(t.id),
                    ),
                  ),
                ],
              ],
            ),

            _section('Hava durumu'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.my_location),
                    title: const Text('Konumumu kullan'),
                    subtitle: const Text('Hava önerisi bulunduğun yere göre gelir'),
                    value: app.useLocation,
                    onChanged: app.setUseLocation,
                  ),
                  if (!app.useLocation)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: DropdownButton<String>(
                        value: app.cityName,
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        borderRadius: BorderRadius.circular(20),
                        items: [for (final c in cities) DropdownMenuItem(value: c.name, child: Text(c.name))],
                        onChanged: (v) {
                          if (v != null) app.setCity(v);
                        },
                      ),
                    ),
                ],
              ),
            ),

            _section('Bildirimler'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Rutin hatırlatmaları'),
                    subtitle: const Text('Bildirimden tek dokunuşla “Yaptım” de'),
                    value: app.notif,
                    onChanged: (v) async {
                      final ok = await app.setNotif(v);
                      if (v && !ok) {
                        messenger.showSnackBar(const SnackBar(
                          content: Text('Bildirim izni verilmedi. Telefon ayarlarından açabilirsin.'),
                        ));
                      }
                    },
                  ),
                  if (app.notif)
                    for (final r in app.routines)
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.only(left: 72, right: 16),
                        title: Text(r.name),
                        trailing: Text(app.timeText(r), style: const TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () => pickTime(context, r),
                      ),
                ],
              ),
            ),

            _section('Haftalık analiz'),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.insights_outlined),
                title: const Text('Haftalık analiz bildirimi'),
                subtitle: const Text('Pazar 20:00\'de kişisel içgörünü gönderir'),
                value: app.weeklyInsight,
                onChanged: (v) async {
                  final ok = await app.setWeeklyInsight(v);
                  if (v && !ok) {
                    messenger.showSnackBar(const SnackBar(
                      content: Text('Bildirim izni verilmedi. Telefon ayarlarından açabilirsin.'),
                    ));
                  }
                },
              ),
            ),

            _section('Bildirim ekranı'),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.push_pin_outlined),
                title: const Text('Kalıcı rutin bildirimi'),
                subtitle: const Text('Sıradaki rutini ve “Yaptım” butonunu bildirim ekranında (kilit ekranı dahil) gösterir'),
                value: app.ongoing,
                onChanged: (v) async {
                  app.setOngoing(v);
                  if (v && !await app.setNotif(app.notif)) {
                    messenger.showSnackBar(const SnackBar(
                      content: Text('Bildirim izni verilmedi. Telefon ayarlarından açabilirsin.'),
                    ));
                  }
                },
              ),
            ),

            _section('Ana ekran widget’ları'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.view_stream_outlined),
                    title: const Text('Küçük widget (4x1)'),
                    subtitle: const Text('Sıradaki rutin ve tek dokunuşla “Yaptım”'),
                    onTap: () => _pin(messenger, false),
                  ),
                  ListTile(
                    leading: const Icon(Icons.checklist),
                    title: const Text('Büyük widget (4x3)'),
                    subtitle: const Text('Bugünün tüm rutinleri, seri ve ilerleme'),
                    onTap: () => _pin(messenger, true),
                  ),
                ],
              ),
            ),

            _section('Diğer'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('Bugünü sıfırla'),
                subtitle: const Text('Bugünkü tüm onayları kaldırır'),
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (d) => AlertDialog(
                      title: const Text('Bugün sıfırlansın mı?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Vazgeç')),
                        TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Sıfırla')),
                      ],
                    ),
                  );
                  if (ok == true) app.resetToday();
                },
              ),
            ),
            if (kDebugMode) ...[
              _section('Geliştirici (yalnızca debug)'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.science_outlined),
                  title: const Text('Örnek veri üret'),
                  subtitle: const Text('Son ~6 ay için gerçekçi rutin geçmişi yazar'),
                  onTap: () async {
                    await seedSampleData();
                    messenger.showSnackBar(const SnackBar(content: Text('Örnek veri yazıldı')));
                  },
                ),
              ),
            ],
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  const BrandLogo(size: 40),
                  const SizedBox(height: 6),
                  Text('Glow Check · Hava verisi: Open-Meteo',
                      style: TextStyle(fontSize: 12, color: subColor(context))),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pin(ScaffoldMessengerState messenger, bool big) async {
    final ok = await app.pinWidget(big: big);
    if (!ok) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Ana ekrana uzun bas → Widget’lar → Glow Check'),
      ));
    }
  }

  Widget _section(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 0, 8),
        child: Text(text.toUpperCase(),
            style: const TextStyle(fontFamily: kPixelFont, fontSize: 20, height: 1, letterSpacing: 1, color: kAccent)),
      );
}
