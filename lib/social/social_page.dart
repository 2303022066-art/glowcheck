import 'package:flutter/material.dart';
import '../game.dart';
import '../pixel.dart';
import '../state.dart';
import '../widgets.dart';
import 'add_friend.dart';
import 'challenge_pages.dart';
import 'frames.dart';
import 'models.dart';
import 'profile_page.dart';
import 'social_state.dart';
import 'social_widgets.dart';

// Sosyal sekmesi: Challenge | Arkadaşlar | Lig
class SocialPage extends StatefulWidget {
  const SocialPage({super.key});

  @override
  State<SocialPage> createState() => _SocialPageState();
}

class _SocialPageState extends State<SocialPage> {
  int _tab = 0;
  bool _weekly = true;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, social]),
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                Expanded(child: Text('SOSYAL', style: pixelTitle(context, size: 34))),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfilePage())),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(social.myName, style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text(levelLine(app.xp),
                              style: TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context))),
                        ],
                      ),
                      const SizedBox(width: 10),
                      const MyAvatar(size: 48),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('Challenge')),
                  ButtonSegment(value: 1, label: Text('Arkadaşlar')),
                  ButtonSegment(value: 2, label: Text('Lig')),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
            ),
            const SizedBox(height: 8),
            if (_tab == 0) ...challengeTab(context),
            if (_tab == 1) ..._friendsTab(context),
            if (_tab == 2) ..._leagueTab(context),
            const SizedBox(height: 18),
            Text(
              'Demo modu: arkadaşların ilerlemesi bu cihazda taklit edilir. Sunucu bağlanınca gerçek eşleşme olacak.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: subColor(context)),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------- arkadaşlar

  List<Widget> _friendsTab(BuildContext context) {
    final friends = social.friends;
    return [
      socialSection(context, 'ARKADAŞLAR', trailing: '${friends.length}'),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => showAddFriendSheet(context),
          icon: const Icon(Icons.person_add_alt_1, size: 18),
          label: const Text('Arkadaş ekle'),
        ),
      ),
      const SizedBox(height: 10),
      if (friends.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Column(
            children: [
              const PixelTomato(cell: 5, check: false),
              const SizedBox(height: 12),
              const Text('Henüz arkadaşın yok', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Rehberinden ya da kodla bir arkadaş ekle, birlikte challenge yapın.',
                  textAlign: TextAlign.center, style: TextStyle(color: subColor(context))),
            ],
          ),
        ),
      for (final f in friends) _friendRow(context, f),
    ];
  }

  Widget _friendRow(BuildContext context, Friend f) {
    final xp = social.friendXp(f);
    final comp = social.friendCompliance(f);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: socialCardDecoration(context),
      child: Row(
        children: [
          FramedAvatar(name: f.name, level: levelOf(xp), size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(levelLine(xp), style: TextStyle(fontFamily: kPixelFont, fontSize: 19, height: 1.1, color: pixelInk(context))),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: PixelBar(value: comp, segments: 12, height: 6, color: doneGreen(context))),
                    const SizedBox(width: 8),
                    Text('%${(comp * 100).round()} bu hafta',
                        style: TextStyle(fontFamily: kPixelFont, fontSize: 17, height: 1, color: subColor(context))),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: (v) {
              if (v == 'del') _confirmRemove(context, f);
            },
            itemBuilder: (_) => const [PopupMenuItem(value: 'del', child: Text('Arkadaşlıktan çıkar'))],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, Friend f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('${f.name} silinsin mi?'),
        content: const Text('Arkadaş listenden çıkar. Birlikte yaptığın challenge\'larda görünmez.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) await social.removeFriend(f.id);
  }

  // ---------------------------------------------------------- lig

  List<Widget> _leagueTab(BuildContext context) {
    final rows = social.leaderboard(weekly: _weekly);
    return [
      socialSection(context, 'LİDERLİK TABLOSU'),
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('Bu hafta')),
            ButtonSegment(value: false, label: Text('Toplam')),
          ],
          selected: {_weekly},
          onSelectionChanged: (s) => setState(() => _weekly = s.first),
        ),
      ),
      const SizedBox(height: 10),
      if (rows.length == 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text('Arkadaş ekleyince sıralamada yarışırsın.', style: TextStyle(color: subColor(context))),
        ),
      for (var i = 0; i < rows.length; i++) _leagueRow(context, i, rows[i]),
    ];
  }

  Widget _leagueRow(BuildContext context, int i, LeaderRow r) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
      decoration: socialCardDecoration(context).copyWith(
        border: Border.all(color: r.isMe ? tomatoColor(context) : (dark ? Colors.white10 : Colors.black12), width: r.isMe ? 1.6 : 1),
      ),
      child: Row(
        children: [
          SizedBox(width: 30, child: Text('${i + 1}', style: TextStyle(fontFamily: kPixelFont, fontSize: 30, height: 1, color: rankColor(context, i)))),
          FramedAvatar(
            name: r.name,
            level: levelOf(r.totalXp),
            size: 44,
            style: r.isMe ? social.avatarStyle : 'letter',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.isMe ? '${r.name} (Sen)' : r.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(levelLine(r.totalXp), style: TextStyle(fontFamily: kPixelFont, fontSize: 17, height: 1.1, color: subColor(context))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DotText('${r.value}', cell: 3.5, color: pixelInk(context)),
              const SizedBox(height: 3),
              Text('XP', style: TextStyle(fontFamily: kPixelFont, fontSize: 16, height: 1, color: subColor(context))),
            ],
          ),
        ],
      ),
    );
  }
}
