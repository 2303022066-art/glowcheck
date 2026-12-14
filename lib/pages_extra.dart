import 'package:flutter/material.dart';
import 'models.dart';
import 'widgets.dart';
import 'state.dart';
import 'data_skin.dart';

// ===============================================================
// 9) MASKE SAYFALARI
// ===============================================================

// İki sekmeli sayfa: Tarifler / Elimde Ne Var?
class MasksPage extends StatelessWidget {
  const MasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Tarifler'),
              Tab(text: 'Elimde Ne Var?'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                MaskGrid(),
                PantryPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void openMask(BuildContext context, HomeMask mask) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => MaskDetailPage(mask: mask)),
  );
}

class MaskGrid extends StatelessWidget {
  const MaskGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: masks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final mask = masks[index];
        return GestureDetector(
          onTap: () => openMask(context, mask),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                GlowImage(path: mask.image, icon: mask.icon, height: 260, width: 200),
                const DarkOverlay(),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(mask.skinType.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 10,
                              letterSpacing: 1,
                              color: Colors.white70)),
                      const SizedBox(height: 2),
                      Text(mask.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text('${mask.minutes} dk',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Elindeki malzemeleri seç, uygun maskeleri gör
class PantryPage extends StatefulWidget {
  const PantryPage({super.key});

  @override
  State<PantryPage> createState() => _PantryPageState();
}

class _PantryPageState extends State<PantryPage> {
  final Set<String> _selected = {};

  // Bütün malzemeleri elinde olan maskeler
  List<HomeMask> get _ready =>
      masks.where((m) => m.needs.every((n) => _selected.contains(n))).toList();

  // En az 1 malzemesi elinde olan ama eksiği olan maskeler
  List<HomeMask> get _almost => masks
      .where((m) =>
          !m.needs.every((n) => _selected.contains(n)) &&
          m.needs.any((n) => _selected.contains(n)))
      .toList();

  @override
  Widget build(BuildContext context) {
    final ready = _ready;
    final almost = _almost;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Mutfağında neler var?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Elindeki malzemeleri seç, sana uygun maskeleri bulalım.',
            style: TextStyle(color: subColor(context))),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: pantry.map((item) {
            return FilterChip(
              label: Text(item),
              selected: _selected.contains(item),
              onSelected: (value) {
                setState(() {
                  if (value) {
                    _selected.add(item);
                  } else {
                    _selected.remove(item);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        if (_selected.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Henüz malzeme seçmedin. Yukarıdan seçmeye başla 🧡'),
            ),
          ),

        if (ready.isNotEmpty) ...[
          const Text('✅ Hemen yapabilirsin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...ready.map((m) => _resultTile(m, [])),
          const SizedBox(height: 16),
        ],

        if (almost.isNotEmpty) ...[
          const Text('🛒 Küçük bir eksikle yapabilirsin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...almost.map((m) {
            final missing =
                m.needs.where((n) => !_selected.contains(n)).toList();
            return _resultTile(m, missing);
          }),
        ],

        // Hiç eşleşme yoksa alternatif öner
        if (_selected.isNotEmpty && ready.isEmpty && almost.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Bu malzemelerle tarif bulamadık 😔',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text(
                      'Alternatif öneri: Bal ve yoğurt almanı öneririz. İkisi de kolay bulunur '
                      've Bal & Yoğurt Maskesi hemen her cilt için uygundur.'),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => openMask(context, masks[1]),
                    child: const Text('Tarife bak'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _resultTile(HomeMask mask, List<String> missing) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: kAccent,
          child: Icon(mask.icon, color: Colors.white),
        ),
        title: Text(mask.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          missing.isEmpty
              ? '${mask.benefit}\n${mask.minutes} dk • ${mask.frequency}'
              : 'Eksik: ${missing.join(", ")}\nAlternatif: ${mask.swap}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openMask(context, mask),
      ),
    );
  }
}

class MaskDetailPage extends StatelessWidget {
  final HomeMask mask;

  const MaskDetailPage({super.key, required this.mask});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 320,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GlowImage(path: mask.image, icon: mask.icon, height: 320),
                const DarkOverlay(),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mask.name,
                          style: const TextStyle(
                              fontSize: 30, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(label: Text(mask.skinType)),
                          Chip(label: Text('${mask.minutes} dk')),
                          Chip(label: Text(mask.frequency)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  icon: Icons.favorite,
                  label: 'Faydası',
                  text: mask.benefit,
                  color: kSand,
                ),
                const SizedBox(height: 8),
                const Text('Malzemeler',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...mask.ingredients.map(
                  (item) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.check_circle,
                        color: kSand),
                    title: Text(item),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Yapılışı',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...mask.howTo.asMap().entries.map(
                      (e) => ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 14,
                          child: Text('${e.key + 1}'),
                        ),
                        title: Text(e.value),
                      ),
                    ),
                const SizedBox(height: 16),
                InfoRow(
                  icon: Icons.warning_amber,
                  label: 'Dikkat',
                  text: mask.warning,
                  color: kSand,
                ),
                InfoRow(
                  icon: Icons.swap_horiz,
                  label: 'Malzeme yoksa ne yapabilirsin?',
                  text: mask.swap,
                  color: kAccent,
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kAccent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${app.userName}, kendine zaman ayırman çok değerli. Maskeni yap, gözlerini kapat ve 10 dakika sadece nefes al 🧡',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===============================================================
// 10) CİLT TİPİ SAYFASI
// ===============================================================

class SkinPage extends StatefulWidget {
  const SkinPage({super.key});

  @override
  State<SkinPage> createState() => _SkinPageState();
}

class _SkinPageState extends State<SkinPage> {
  String _selectedSkin = 'Yağlı';

  @override
  Widget build(BuildContext context) {
    final advice = skinAdvice[_selectedSkin]!;
    final List<String> products = advice['products'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${app.userName}, cilt tipini seç',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: skinAdvice.keys.map((type) {
            return ChoiceChip(
              label: Text(type),
              selected: _selectedSkin == type,
              onSelected: (_) {
                setState(() {
                  _selectedSkin = type;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$_selectedSkin cilt için ipucu',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(advice['tip']),
                const Divider(height: 28),
                const Text('Önerilen ürünler',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...products.map(
                  (p) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.shopping_bag_outlined),
                    title: Text(p),
                  ),
                ),
                const Divider(height: 28),
                const Text('Önerilen maske',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.spa, color: kAccent),
                  title: Text(advice['mask']),
                ),
                const Divider(height: 28),
                InfoRow(
                  icon: Icons.block,
                  label: 'Kaçınman gerekenler',
                  text: advice['avoid'],
                  color: kSand,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Not: Ürün adları örnektir. Satın almadan önce güncel içerik ve fiyatları kontrol et.',
          style: TextStyle(fontSize: 12, color: subColor(context)),
        ),
      ],
    );
  }
}
