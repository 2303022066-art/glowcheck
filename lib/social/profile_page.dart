import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../actions.dart';
import '../game.dart';
import '../pixel.dart';
import '../state.dart';
import '../widgets.dart';
import 'frames.dart';
import 'social_state.dart';
import 'social_widgets.dart';

// Profil: avatar + çerçeve, seviye, XP, seri, rozetler, arkadaşlık kodu
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PROFİL', style: pixelTitle(context, size: 30))),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([app, social]),
          builder: (context, _) => _body(context),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final ink = pixelInk(context);
    final label = TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context));
    final tier = frameTierFor(app.level);
    final next = nextFrameTier(app.level);
    final badges = app.badges;
    final unlocked = badges.where((b) => b.unlocked).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
          decoration: socialCardDecoration(context),
          child: Column(
            children: [
              MyAvatar(size: 140),
              const SizedBox(height: 14),
              Text(social.myName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(levelName(), style: TextStyle(fontFamily: kPixelFont, fontSize: 22, color: ink)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _stat(context, 'TOPLAM XP', DotText('${app.xp}', cell: 5, color: ink)),
                  _stat(
                    context,
                    'SERİ',
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Opacity(opacity: app.streak > 0 ? 1 : 0.35, child: const PixelFlame(cell: 4)),
                      const SizedBox(width: 6),
                      DotText('${app.streak}', cell: 5, color: ink),
                    ]),
                  ),
                  _stat(context, 'ROZET', DotText('$unlocked/${badges.length}', cell: 5, color: ink)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('SEV ${app.level}', style: label),
                  const Spacer(),
                  Text(xpLabelProfile(), style: label),
                ],
              ),
              const SizedBox(height: 6),
              PixelBar(value: app.levelXp / app.levelNeed, segments: 24, height: 10),
            ],
          ),
        ),

        socialSection(context, 'ÇERÇEVELER'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: socialCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (next != null) ...[
                Text('Sonraki çerçeve: ${next.name} (Sev ${next.minLevel})',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${(next.minXp - app.xp).clamp(0, 1 << 30)} XP kaldı',
                    style: TextStyle(color: tomatoColor(context), fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                PixelBar(
                  value: ((app.xp - tier.minXp) / (next.minXp - tier.minXp)).clamp(0.0, 1.0),
                  segments: 24,
                  height: 10,
                ),
              ] else
                Text('En üst çerçevedesin: ${tier.name}. Tebrikler!',
                    style: TextStyle(fontWeight: FontWeight.w700, color: doneGreen(context))),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (final t in kFrameTiers) _frameTile(context, t)],
              ),
              const SizedBox(height: 6),
              Text('Kilitli çerçevelere dokunup önizleyebilirsin.',
                  style: TextStyle(fontSize: 12, color: subColor(context))),
            ],
          ),
        ),

        socialSection(context, 'AVATAR'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: socialCardDecoration(context),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'letter', label: Text('Baş harf')),
                ButtonSegment(value: 'pixel', label: Text('Piksel')),
              ],
              selected: {social.avatarStyle},
              onSelectionChanged: (s) => social.setAvatarStyle(s.first),
            ),
          ),
        ),

        socialSection(context, 'ARKADAŞLIK KODUM'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: socialCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(social.myCode, style: TextStyle(fontFamily: kPixelFont, fontSize: 38, color: ink))),
                  IconButton(
                    tooltip: 'Kopyala',
                    icon: const Icon(Icons.copy),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: social.myCode));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kod kopyalandı')));
                      }
                    },
                  ),
                ],
              ),
              Text('Arkadaşların bu kodu "Kodla katıl" alanına girerek seni ekleyebilir.',
                  style: TextStyle(fontSize: 12, color: subColor(context))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => shareInvite(context),
                  icon: const Icon(Icons.ios_share, size: 18),
                  label: const Text('Davet gönder (WhatsApp / SMS)'),
                ),
              ),
            ],
          ),
        ),

        socialSection(context, 'ROZETLER', trailing: '$unlocked/${badges.length}'),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.82,
          children: [for (final b in badges) _badge(context, b)],
        ),
      ],
    );
  }

  String xpLabelProfile() => '${app.levelXp}/${app.levelNeed} XP';

  Widget _stat(BuildContext context, String label, Widget value) => Column(
        children: [
          Text(label, style: TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context))),
          const SizedBox(height: 8),
          value,
        ],
      );

  Widget _frameTile(BuildContext context, FrameTier t) {
    final locked = app.level < t.minLevel;
    final current = frameTierFor(app.level).index == t.index;
    return GestureDetector(
      onTap: () => _preview(context, t),
      child: SizedBox(
        width: 58,
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: locked ? 0.4 : 1,
                  child: FramedAvatar(name: social.myName, level: app.level, size: 54, tier: t, style: social.avatarStyle),
                ),
                if (locked) PixelSprite(lockRows, mono: Colors.white, cell: 3, gap: 0.08),
              ],
            ),
            const SizedBox(height: 6),
            Text(t.name,
                style: TextStyle(
                    fontFamily: kPixelFont,
                    fontSize: 18,
                    height: 1,
                    color: current ? tomatoColor(context) : subColor(context))),
            Text('Sev ${t.minLevel}+', style: TextStyle(fontSize: 11, color: subColor(context))),
          ],
        ),
      ),
    );
  }

  void _preview(BuildContext context, FrameTier t) {
    final locked = app.level < t.minLevel;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FramedAvatar(name: social.myName, level: app.level, size: 150, tier: t, style: social.avatarStyle),
            const SizedBox(height: 14),
            Text('${t.name.toUpperCase()} ÇERÇEVE', style: pixelTitle(context, size: 32)),
            const SizedBox(height: 4),
            Text(t.blurb, textAlign: TextAlign.center, style: TextStyle(color: subColor(context))),
            const SizedBox(height: 10),
            Text(
              locked
                  ? 'Sev ${t.minLevel} gerekir · ${(t.minXp - app.xp).clamp(0, 1 << 30)} XP kaldı'
                  : 'Açık: şu an bu seviye için geçerli çerçeve.',
              style: TextStyle(fontWeight: FontWeight.w700, color: locked ? tomatoColor(context) : doneGreen(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(BuildContext context, GameBadge b) {
    final on = b.unlocked;
    final color = on ? tomatoColor(context) : pixelDim(context);
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${b.title}: ${b.desc}'))),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: socialCardDecoration(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PixelSprite(badgeRows(b.icon), mono: color, cell: 4, gap: 0.08),
            const SizedBox(height: 8),
            Text(b.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(fontSize: 11, height: 1.15, color: on ? null : subColor(context))),
          ],
        ),
      ),
    );
  }
}
