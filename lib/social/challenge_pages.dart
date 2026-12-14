import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../game.dart';
import '../pixel.dart';
import '../state.dart';
import '../widgets.dart';
import 'add_friend.dart';
import 'frames.dart';
import 'models.dart';
import 'social_state.dart';
import 'social_widgets.dart';

const _months = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
const _dayAbbr = ['PZT', 'SAL', 'ÇAR', 'PER', 'CUM', 'CMT', 'PAZ'];

String _dm(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String weekRange(Challenge c) => '${_dm(c.weekStart)} - ${_dm(c.weekEnd)}';

// ===============================================================
// SOSYAL SEKMESİ: CHALLENGE LİSTESİ
// ===============================================================
List<Widget> challengeTab(BuildContext context) {
  final running = social.running;
  final past = social.past;
  return [
    socialSection(context, 'CHALLENGE'),
    SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChallengeCreatePage())),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Yeni challenge'),
      ),
    ),
    const SizedBox(height: 10),
    if (running.isEmpty && past.isEmpty)
      Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Column(
          children: [
            PixelSprite(trophyRows, mono: pixelDim(context), cell: 7, gap: 0.08),
            const SizedBox(height: 14),
            const Text('Arkadaşınla yarış', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Ortak bir rutin listesi seç, hafta boyunca herkes kendi kutularını doldursun. Hafta sonunda kazanan belli olur.',
                textAlign: TextAlign.center, style: TextStyle(color: subColor(context))),
          ],
        ),
      ),
    for (final c in running) _challengeCard(context, c),
    if (past.isNotEmpty) socialSection(context, 'GEÇMİŞ', trailing: '${past.length}'),
    for (final c in past) _challengeCard(context, c),
  ];
}

Widget _challengeCard(BuildContext context, Challenge c) {
  final phase = social.phaseOf(c);
  final st = c.result?.standings ?? social.standings(c);
  final myRank = st.indexWhere((s) => s.isMe) + 1;
  final me = st.firstWhere((s) => s.isMe, orElse: () => const Standing(id: kMeId, name: '', xp: 0, points: 0, fullDays: 0));
  final r = c.result;
  final dark = Theme.of(context).brightness == Brightness.dark;
  String status;
  Color statusColor;
  switch (phase) {
    case ChallengePhase.upcoming:
      status = 'BAŞLAMADI';
      statusColor = subColor(context);
    case ChallengePhase.active:
      status = 'DEVAM EDİYOR';
      statusColor = doneGreen(context);
    case ChallengePhase.finished:
      status = 'BİTTİ';
      statusColor = subColor(context);
  }
  return GestureDetector(
    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChallengeDetailPage(id: c.id))),
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: socialCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(c.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              ),
              PixelTag(status, color: statusColor),
            ],
          ),
          const SizedBox(height: 2),
          Text('${weekRange(c)} · ${c.tasks.length} görev', style: TextStyle(color: subColor(context), fontSize: 13)),
          const SizedBox(height: 10),
          Row(
            children: [
              // Katılımcı avatarları
              for (final s in st.take(5))
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: FramedAvatar(
                      name: s.name, level: levelOf(s.xp), size: 30, animate: false, style: s.isMe ? social.avatarStyle : 'letter'),
                ),
              const Spacer(),
              if (phase == ChallengePhase.finished && r != null) ...[
                Icon(r.iWon ? Icons.emoji_events : Icons.flag_outlined,
                    size: 18, color: r.iWon ? rankColor(context, 0) : subColor(context)),
                const SizedBox(width: 6),
                Text(r.winnerIds.isEmpty ? 'Kazanan yok' : (r.iWon ? 'Kazandın!' : '${r.winners.first.name} kazandı'),
                    style: TextStyle(fontWeight: FontWeight.w700, color: r.iWon ? rankColor(context, 0) : null)),
              ] else if (phase == ChallengePhase.active)
                Text('#$myRank · ${me.points} p',
                    style: TextStyle(fontFamily: kPixelFont, fontSize: 24, height: 1, color: dark ? kPixelGray : const Color(0xFF2A2A2A))),
            ],
          ),
        ],
      ),
    ),
  );
}

// ===============================================================
// YENİ CHALLENGE
// ===============================================================
class ChallengeCreatePage extends StatefulWidget {
  const ChallengeCreatePage({super.key});

  @override
  State<ChallengeCreatePage> createState() => _ChallengeCreatePageState();
}

class _ChallengeCreatePageState extends State<ChallengeCreatePage> {
  final _title = TextEditingController();
  final _step = TextEditingController();
  final Set<String> _friends = {};
  final Set<String> _routineIds = {};
  final List<String> _newSteps = [];
  int _weekOffset = 0;

  @override
  void dispose() {
    _title.dispose();
    _step.dispose();
    super.dispose();
  }

  DateTime _weekStart(int offset) => mondayOf(DateTime.now()).add(Duration(days: 7 * offset));

  void _addStep() {
    final t = _step.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _newSteps.add(t);
      _step.clear();
    });
  }

  Future<void> _create() async {
    _addStep();
    final messenger = ScaffoldMessenger.of(context);
    if (_friends.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('En az bir arkadaş seç')));
      return;
    }
    final tasks = <ChallengeTask>[
      for (final r in app.routines)
        if (_routineIds.contains(r.id)) ChallengeTask('r_${r.id}', r.name, routineId: r.id),
      for (var i = 0; i < _newSteps.length; i++) ChallengeTask('n$i', _newSteps[i]),
    ];
    if (tasks.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('En az bir ortak rutin ya da adım seç')));
      return;
    }
    final c = await social.createChallenge(
      title: _title.text,
      weekStart: _weekStart(_weekOffset),
      friendIds: _friends.toList(),
      tasks: tasks,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChallengeDetailPage(id: c.id)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('YENİ CHALLENGE', style: pixelTitle(context, size: 30))),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([app, social]),
          builder: (context, _) {
            final friends = social.friends;
            final routines = app.routines;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                TextField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Challenge adı (örn. Sabah Rutini Yarışı)',
                    prefixIcon: const Icon(Icons.emoji_events_outlined),
                    filled: true,
                    fillColor: cardColor(context),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                  ),
                ),
                socialSection(context, 'KİMLERLE?', trailing: '${_friends.length}'),
                if (friends.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: socialCardDecoration(context),
                    child: Column(
                      children: [
                        Text('Önce bir arkadaş eklemelisin.', style: TextStyle(color: subColor(context))),
                        const SizedBox(height: 8),
                        OutlinedButton(onPressed: () => showAddFriendSheet(context), child: const Text('Arkadaş ekle')),
                      ],
                    ),
                  ),
                for (final f in friends)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.trailing,
                    value: _friends.contains(f.id),
                    onChanged: (v) => setState(() => v == true ? _friends.add(f.id) : _friends.remove(f.id)),
                    secondary: FramedAvatar(name: f.name, level: levelOf(social.friendXp(f)), size: 40, animate: false),
                    title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(levelLine(social.friendXp(f))),
                  ),
                socialSection(context, 'ORTAK RUTİNLER'),
                if (routines.isNotEmpty)
                  Text('Mevcut rutinlerinden seç (onayların otomatik sayılır)',
                      style: TextStyle(fontSize: 12, color: subColor(context))),
                for (final r in routines)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.trailing,
                    value: _routineIds.contains(r.id),
                    onChanged: (v) => setState(() => v == true ? _routineIds.add(r.id) : _routineIds.remove(r.id)),
                    title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${r.steps.length} adım · ${app.timeText(r)}'),
                  ),
                const SizedBox(height: 6),
                Text('Ya da yeni adım ekle (challenge için tek dokunuşla işaretlenir)',
                    style: TextStyle(fontSize: 12, color: subColor(context))),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _step,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _addStep(),
                        decoration: InputDecoration(
                          hintText: 'örn. 2 litre su',
                          filled: true,
                          fillColor: cardColor(context),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    IconButton(onPressed: _addStep, icon: const Icon(Icons.add_circle, size: 30)),
                  ],
                ),
                if (_newSteps.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (var i = 0; i < _newSteps.length; i++)
                          InputChip(label: Text(_newSteps[i]), onDeleted: () => setState(() => _newSteps.removeAt(i))),
                      ],
                    ),
                  ),
                socialSection(context, 'BAŞLANGIÇ HAFTASI'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var o = 0; o < 3; o++)
                      ChoiceChip(
                        selected: _weekOffset == o,
                        label: Text('${const ['Bu hafta', 'Gelecek hafta', '2 hafta sonra'][o]} · ${_dm(_weekStart(o))} - ${_dm(_weekStart(o).add(const Duration(days: 6)))}'),
                        onSelected: (_) => setState(() => _weekOffset = o),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Puan: yapılan görev başına $kChallengePointsPerTask, günün tüm görevleri için +$kChallengeFullDayBonus bonus. '
                  'Hafta bitince en yüksek puanlı kazanır: kazanan +${kXpChallengeWin + kXpChallengeParticipate} XP, katılan +$kXpChallengeParticipate XP.',
                  style: TextStyle(fontSize: 12, color: subColor(context)),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27))),
                    onPressed: _create,
                    child: const Text('CHALLENGE\'I BAŞLAT', style: TextStyle(fontSize: 15, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ===============================================================
// CHALLENGE DETAYI: bugün, sıralama, ortak takvim
// ===============================================================
class ChallengeDetailPage extends StatelessWidget {
  final String id;
  const ChallengeDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, social]),
      builder: (context, _) {
        final c = social.challengeById(id);
        if (c == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('Challenge bulunamadı')));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(c.title.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: pixelTitle(context, size: 26)),
          ),
          body: SafeArea(child: _body(context, c)),
        );
      },
    );
  }

  Widget _body(BuildContext context, Challenge c) {
    final phase = social.phaseOf(c);
    final st = c.result?.standings ?? social.standings(c);
    final res = c.result;
    final todayIdx = social.todayIndex(c);
    final label = TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context));
    final daysLeft = (6 - todayIdx + 1).clamp(0, 7);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: socialCardDecoration(context),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('HAFTA', style: label),
                    const SizedBox(height: 4),
                    Text(weekRange(c), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      switch (phase) {
                        ChallengePhase.upcoming => 'Pazartesi başlıyor',
                        ChallengePhase.active => daysLeft <= 1 ? 'Son gün!' : '$daysLeft gün kaldı',
                        ChallengePhase.finished => 'Bitti',
                      },
                      style: TextStyle(color: phase == ChallengePhase.active ? doneGreen(context) : subColor(context), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('GÖREV', style: label),
                  const SizedBox(height: 4),
                  DotText('${c.tasks.length}', cell: 5),
                ],
              ),
            ],
          ),
        ),

        if (phase == ChallengePhase.finished && res != null) _winnerBanner(context, c, res),

        // Bugün: tek dokunuşla işaretle
        if (phase == ChallengePhase.active) ...[
          socialSection(context, 'BUGÜN', trailing: _dayTag(c, todayIdx)),
          Container(
            decoration: socialCardDecoration(context),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              children: [
                for (final t in c.tasks)
                  Row(
                    children: [
                      PixelCheck(
                        done: social.myTaskDone(c, todayIdx, t),
                        size: 28,
                        onTap: () => social.toggleMyTask(context, c, t),
                      ),
                      Expanded(
                        child: Text(t.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: social.myTaskDone(c, todayIdx, t) ? TextDecoration.lineThrough : null,
                              color: social.myTaskDone(c, todayIdx, t) ? subColor(context) : null,
                            )),
                      ),
                      if (t.routineId != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text('RUTİN', style: label),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ] else if (phase == ChallengePhase.upcoming) ...[
          socialSection(context, 'GÖREVLER'),
          for (final t in c.tasks) ListTile(dense: true, leading: const Icon(Icons.radio_button_unchecked, size: 18), title: Text(t.title)),
        ],

        socialSection(context, phase == ChallengePhase.finished ? 'SONUÇ' : 'CANLI SIRALAMA'),
        for (var i = 0; i < st.length; i++) _standingRow(context, c, i, st[i], res),

        socialSection(context, 'ORTAK TAKVİM'),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          decoration: socialCardDecoration(context),
          child: _ChallengeGrid(challenge: c),
        ),
        const SizedBox(height: 6),
        Text('Yeşil kutu: yapıldı. Kendi satırında bugünü yukarıdan işaretlersin.',
            style: TextStyle(fontSize: 12, color: subColor(context))),

        if (kDebugMode) _debugTools(context, c, phase),

        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () => _confirmDelete(context, c),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Challenge\'ı sil'),
          ),
        ),
      ],
    );
  }

  String _dayTag(Challenge c, int idx) {
    if (idx < 0 || idx > 6) return '';
    return _dayAbbr[idx];
  }

  Widget _winnerBanner(BuildContext context, Challenge c, ChallengeResult r) {
    final gold = rankColor(context, 0);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: socialCardDecoration(context).copyWith(border: Border.all(color: gold, width: 1.4)),
      child: Row(
        children: [
          PixelSprite(trophyRows, mono: r.winnerIds.isEmpty ? subColor(context) : gold, cell: 5, gap: 0.08),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(social.winnerHeadline(r), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                if (r.xpGained > 0)
                  Text('+${r.xpGained} XP kazandın', style: TextStyle(color: doneGreen(context), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          TextButton(onPressed: () => social.replayCelebration(context, c), child: const Text('Kutla')),
        ],
      ),
    );
  }

  Widget _standingRow(BuildContext context, Challenge c, int i, Standing s, ChallengeResult? res) {
    final isWinner = res != null && res.winnerIds.contains(s.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
      decoration: socialCardDecoration(context).copyWith(
        border: Border.all(
            color: s.isMe ? tomatoColor(context) : (Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.black12),
            width: s.isMe ? 1.6 : 1),
      ),
      child: Row(
        children: [
          SizedBox(width: 28, child: Text('${i + 1}', style: TextStyle(fontFamily: kPixelFont, fontSize: 28, height: 1, color: rankColor(context, i)))),
          FramedAvatar(name: s.name, level: levelOf(s.xp), size: 42, style: s.isMe ? social.avatarStyle : 'letter'),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(s.isMe ? '${s.name} (Sen)' : s.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    if (isWinner) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.emoji_events, size: 16, color: rankColor(context, 0)),
                    ],
                  ],
                ),
                Text('${s.fullDays} tam gün', style: TextStyle(fontFamily: kPixelFont, fontSize: 17, height: 1.1, color: subColor(context))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DotText('${s.points}', cell: 3.5, color: pixelInk(context)),
              const SizedBox(height: 3),
              Text('PUAN', style: TextStyle(fontFamily: kPixelFont, fontSize: 16, height: 1, color: subColor(context))),
            ],
          ),
        ],
      ),
    );
  }

  // Yalnızca debug derlemelerinde: hafta sonu akışını test et
  Widget _debugTools(BuildContext context, Challenge c, ChallengePhase phase) {
    if (phase == ChallengePhase.finished) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TEST (yalnızca debug)', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.orange)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => social.debugFillMyWeek(c),
                child: const Text('Haftayı doldur (ben)'),
              ),
              FilledButton(
                onPressed: () async {
                  await social.debugFinish(c);
                  if (context.mounted) await social.checkFinished(context);
                },
                child: const Text('Haftayı bitir (test)'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Challenge c) async {
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Challenge silinsin mi?'),
        content: const Text('Bu challenge ve sonuçları listeden kaldırılır. Kazandığın XP geri alınmaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await social.deleteChallenge(c.id);
      nav.pop();
    }
  }
}

// ===============================================================
// ORTAK TAKVİM IZGARASI: satırlar kişiler, sütunlar 7 gün
// ===============================================================
class _ChallengeGrid extends StatelessWidget {
  final Challenge challenge;
  const _ChallengeGrid({required this.challenge});

  @override
  Widget build(BuildContext context) {
    final c = challenge;
    final todayIdx = social.todayIndex(c);
    final ids = social.participantIds(c);
    final head = TextStyle(fontFamily: kPixelFont, fontSize: 17, height: 1, color: subColor(context));
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 96),
            for (var d = 0; d < 7; d++)
              Expanded(
                child: Column(
                  children: [
                    Text(_dayAbbr[d], style: head.copyWith(color: d == todayIdx ? tomatoColor(context) : null)),
                    const SizedBox(height: 2),
                    Text('${social.dayOf(c, d).day}', style: head.copyWith(fontSize: 15)),
                    const SizedBox(height: 3),
                    Container(height: 2, color: d == todayIdx ? tomatoColor(context) : Colors.transparent, margin: const EdgeInsets.symmetric(horizontal: 6)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final pid in ids)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  child: Row(
                    children: [
                      FramedAvatar(
                        name: social.nameOf(pid),
                        level: levelOf(social.xpOf(pid)),
                        size: 28,
                        animate: false,
                        style: pid == kMeId ? social.avatarStyle : 'letter',
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(pid == kMeId ? 'Sen' : social.nameOf(pid),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: pid == kMeId ? FontWeight.w800 : FontWeight.w600, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: SizedBox(
                        height: 40,
                        child: CustomPaint(
                          painter: _CellPainter(
                            done: social.dayCells(c, pid, d),
                            future: d > todayIdx,
                            on: doneGreen(context),
                            off: pixelDim(context),
                            frame: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : Colors.black12,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CellPainter extends CustomPainter {
  final List<bool> done;
  final bool future;
  final Color on;
  final Color off;
  final Color frame;
  _CellPainter({required this.done, required this.future, required this.on, required this.off, required this.frame});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = false;
    final n = done.length;
    final full = n > 0 && done.every((x) => x);
    // zemin
    p.color = full ? on.withValues(alpha: 0.18) : frame.withValues(alpha: 0.22);
    canvas.drawRect(Offset.zero & size, p);
    if (future || n == 0) return;
    final cols = n <= 1 ? 1 : (n <= 4 ? 2 : 3);
    final rows = (n / cols).ceil();
    const gap = 2.0;
    final cw = (size.width - gap * (cols + 1)) / cols;
    final ch = (size.height - gap * (rows + 1)) / rows;
    final s = cw < ch ? cw : ch;
    final ox = (size.width - (s * cols + gap * (cols - 1))) / 2;
    final oy = (size.height - (s * rows + gap * (rows - 1))) / 2;
    for (var i = 0; i < n; i++) {
      final cx = i % cols, cy = i ~/ cols;
      p.color = done[i] ? on : off;
      canvas.drawRect(
        Rect.fromLTWH((ox + cx * (s + gap)).floorToDouble(), (oy + cy * (s + gap)).floorToDouble(), s.floorToDouble(), s.floorToDouble()),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_CellPainter o) => !listEquals(o.done, done) || o.future != future || o.on != on || o.off != off;
}
