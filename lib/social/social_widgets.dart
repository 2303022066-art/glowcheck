import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../game.dart';
import '../pixel.dart';
import '../state.dart';
import '../widgets.dart';
import 'frames.dart';
import 'social_state.dart';

// Oyun kartı yüzeyi (Bugün sayfasındaki kartla aynı görünüm)
BoxDecoration socialCardDecoration(BuildContext c) {
  final dark = Theme.of(c).brightness == Brightness.dark;
  return BoxDecoration(
    color: dark ? const Color(0xFF1C1C1C) : Colors.white,
    borderRadius: BorderRadius.circular(kRadius),
    border: Border.all(color: dark ? Colors.white10 : Colors.black12),
  );
}

Widget socialSection(BuildContext context, String t, {String? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 0, 8),
      child: Row(
        children: [
          Text(t, style: TextStyle(fontFamily: kPixelFont, fontSize: 22, height: 1, color: subColor(context))),
          const Spacer(),
          if (trailing != null)
            Text(trailing, style: TextStyle(fontFamily: kPixelFont, fontSize: 18, height: 1, color: subColor(context))),
        ],
      ),
    );

// Kullanıcının kendi çerçeveli avatarı (Bugün başlığı, profil, sıralamalar)
class MyAvatar extends StatelessWidget {
  final double size;
  final bool animate;
  const MyAvatar({super.key, this.size = 44, this.animate = true});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([app, social]),
        builder: (_, _) => FramedAvatar(
          name: social.myName,
          level: app.level,
          size: size,
          style: social.avatarStyle,
          animate: animate,
        ),
      );
}

// Davet metnini paylaşım sayfasıyla gönder (WhatsApp / SMS / diğer)
Future<void> shareInvite(BuildContext context, {String? toName}) async {
  final text = toName == null ? social.inviteText() : 'Selam $toName! ${social.inviteText()}';
  try {
    await SharePlus.instance.share(ShareParams(text: text, subject: 'Glow Check daveti'));
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Paylaşım açılamadı, davet metni kopyalandı.')));
    }
  }
}

// Piksel rozet ikonu eşlemesi
List<String> badgeRows(String icon) => switch (icon) {
      'check' => checkRows,
      'flame' => flameRows,
      'tomato' => tomatoRows,
      'star' => starRows,
      _ => trophyRows,
    };

String levelLine(int xp) {
  final l = levelOf(xp);
  return 'SEV $l · ${levelTitle(l)}';
}

// Küçük sıra rozeti (1,2,3)
Color rankColor(BuildContext context, int i) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (i) {
    0 => dark ? kFlameYellow : const Color(0xFFC98A00),
    1 => dark ? const Color(0xFFC3CAD6) : const Color(0xFF7C8596),
    2 => dark ? const Color(0xFFD08A4E) : const Color(0xFF9A5A22),
    _ => subColor(context),
  };
}
