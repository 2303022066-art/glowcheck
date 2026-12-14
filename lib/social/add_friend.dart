import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../pixel.dart';
import '../widgets.dart';
import 'frames.dart';
import 'repository.dart';
import 'social_state.dart';
import 'social_widgets.dart';

// Arkadaş ekleme: rehber / kod / isimle / davet linki.
// DEMO: eklenen kişi cihazda taklit edilir; sunucu bağlanınca davet kabul akışı gerçek olur.
Future<void> showAddFriendSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      Widget tile(IconData icon, String title, String sub, VoidCallback onTap) => ListTile(
            leading: Icon(icon, color: tomatoColor(sheet)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(sub, style: TextStyle(color: subColor(sheet), fontSize: 12)),
            onTap: () {
              Navigator.pop(sheet);
              onTap();
            },
          );
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('ARKADAŞ EKLE', style: pixelTitle(sheet, size: 28)),
              const SizedBox(height: 6),
              tile(Icons.contacts_outlined, 'Rehberden ekle', 'Kişi seç, davet mesajını WhatsApp / SMS ile gönder',
                  () => addFromContacts(context)),
              tile(Icons.pin_outlined, 'Kodla katıl', 'Arkadaşının GLOW-XXXX kodunu gir', () => enterCodeDialog(context)),
              tile(Icons.person_add_alt, 'İsimle ekle', 'Rehbere erişmeden elle isim yaz', () => manualDialog(context)),
              tile(Icons.ios_share, 'Davet gönder', 'Kodunu WhatsApp / SMS ile paylaş', () => shareInvite(context)),
            ],
          ),
        ),
      );
    },
  );
}

void _toast(BuildContext context, String msg) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

// ---- rehber

// İzin yalnızca bu fonksiyon çağrılınca (kullanıcı "Rehberden ekle"ye dokununca) istenir.
Future<void> addFromContacts(BuildContext context) async {
  PermissionStatus st;
  try {
    st = await FlutterContacts.permissions.request(PermissionType.read);
  } catch (_) {
    st = PermissionStatus.denied;
  }
  if (!context.mounted) return;
  if (st == PermissionStatus.granted || st == PermissionStatus.limited) {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContactPickerPage()));
    return;
  }
  final forever = st == PermissionStatus.permanentlyDenied || st == PermissionStatus.restricted;
  await showDialog<void>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text('Rehber izni gerekli'),
      content: Text(
        forever
            ? 'Rehber izni kapalı. Rehberden arkadaş eklemek için ayarlardan izin verebilir ya da isim / kodla ekleyebilirsin.'
            : 'Rehberindeki kişileri göstermek için izne ihtiyacımız var. İstersen izin vermeden isim ya da kodla da arkadaş ekleyebilirsin.',
      ),
      actions: [
        if (forever)
          TextButton(
            onPressed: () {
              Navigator.pop(d);
              FlutterContacts.permissions.openSettings();
            },
            child: const Text('Ayarları aç'),
          ),
        TextButton(
          onPressed: () {
            Navigator.pop(d);
            manualDialog(context);
          },
          child: const Text('Elle isim gir'),
        ),
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('Tamam')),
      ],
    ),
  );
}

class ContactPickerPage extends StatefulWidget {
  const ContactPickerPage({super.key});

  @override
  State<ContactPickerPage> createState() => _ContactPickerPageState();
}

class _PickItem {
  final String name;
  final String phone;
  const _PickItem(this.name, this.phone);
}

class _ContactPickerPageState extends State<ContactPickerPage> {
  List<_PickItem>? _all;
  String _q = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await FlutterContacts.getAll(properties: {ContactProperty.phone});
      final items = <_PickItem>[
        for (final c in list)
          if ((c.displayName ?? '').trim().isNotEmpty)
            _PickItem(c.displayName!.trim(), c.phones.isEmpty ? '' : c.phones.first.number),
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      if (mounted) setState(() => _all = items);
    } catch (e) {
      if (mounted) setState(() => _error = 'Rehber okunamadı.');
    }
  }

  Future<void> _pick(_PickItem it) async {
    try {
      await social.addFromContact(it.name, phone: it.phone);
    } on SocialException catch (e) {
      if (mounted) _toast(context, e.message);
      return;
    }
    if (!mounted) return;
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Davet mesajını paylaşım sayfasıyla gönder
    await shareInvite(context, toName: it.name.split(' ').first);
    nav.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${it.name} arkadaş listene eklendi (demo)')));
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    final shown = all == null
        ? const <_PickItem>[]
        : [for (final c in all) if (c.name.toLowerCase().contains(_q.toLowerCase())) c];
    return Scaffold(
      appBar: AppBar(title: Text('REHBER', style: pixelTitle(context, size: 30))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: 'Kişi ara',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: cardColor(context),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: _error != null
                  ? Center(child: Text(_error!))
                  : all == null
                      ? const Center(child: CircularProgressIndicator())
                      : shown.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(all.isEmpty ? 'Rehberinde kişi yok.' : 'Eşleşen kişi yok.',
                                        style: TextStyle(color: subColor(context))),
                                    const SizedBox(height: 10),
                                    OutlinedButton(
                                      onPressed: () => manualDialog(context),
                                      child: const Text('Elle isim gir'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: shown.length,
                              itemBuilder: (_, i) {
                                final it = shown[i];
                                return ListTile(
                                  leading: FramedAvatar(name: it.name, level: 1, size: 40, animate: false),
                                  title: Text(it.name),
                                  subtitle: it.phone.isEmpty ? null : Text(it.phone),
                                  trailing: const Icon(Icons.send, size: 18),
                                  onTap: () => _pick(it),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- kod ile katıl

Future<void> enterCodeDialog(BuildContext context) async {
  final c = TextEditingController();
  String? err;
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => StatefulBuilder(
      builder: (d, setS) => AlertDialog(
        title: const Text('Kodla katıl'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: c,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(hintText: 'GLOW-7K3P', errorText: err),
            ),
            const SizedBox(height: 8),
            Text('Kodlar GLOW- ile başlar. Demo modda herhangi bir geçerli kod bir arkadaş oluşturur.',
                style: TextStyle(fontSize: 12, color: subColor(d))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Vazgeç')),
          TextButton(
            onPressed: () async {
              try {
                final f = await social.addByCode(c.text);
                if (d.mounted) Navigator.pop(d, true);
                if (context.mounted) _toast(context, '${f.name} arkadaş listene eklendi (demo)');
              } on SocialException catch (e) {
                setS(() => err = e.message);
              }
            },
            child: const Text('Katıl'),
          ),
        ],
      ),
    ),
  );
  c.dispose();
  if (ok != true) return;
}

// ---- elle isim

Future<void> manualDialog(BuildContext context) async {
  final c = TextEditingController();
  String? err;
  await showDialog<void>(
    context: context,
    builder: (d) => StatefulBuilder(
      builder: (d, setS) => AlertDialog(
        title: const Text('İsimle ekle'),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: 'Arkadaşının adı', errorText: err),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Vazgeç')),
          TextButton(
            onPressed: () async {
              try {
                final f = await social.addManual(c.text);
                if (d.mounted) Navigator.pop(d);
                if (context.mounted) _toast(context, '${f.name} arkadaş listene eklendi (demo)');
                if (context.mounted) await shareInvite(context, toName: f.name);
              } on SocialException catch (e) {
                setS(() => err = e.message);
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    ),
  );
  c.dispose();
}
