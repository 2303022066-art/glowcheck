import 'package:flutter/material.dart';
import 'pixel.dart';

// ===============================================================
// RENKLER (piksel / flip-clock konsepti)
//   Siyah zemin, acik gri piksel yazi, domates kirmizisi vurgu, yaprak yesili "tamam"
// ===============================================================
const Color kInk = Color(0xFF0A0A0A);
const Color kSurfaceDark = Color(0xFF141414); // karanlık mod kart rengi
const Color kAccent = Color(0xFFE5483A); // domates kirmizisi
const Color kSand = Color(0xFFB9B9B9); // piksel gri

const double kRadius = 18;
const double kDialogRadius = 32;

ThemeData buildTheme(Brightness b, [Color accent = kAccent]) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: b, dynamicSchemeVariant: DynamicSchemeVariant.neutral).copyWith(
    primary: accent,
    onPrimary: Colors.white,
    secondary: kSand,
    onSecondary: kInk,
    surface: dark ? kSurfaceDark : Colors.white,
    onSurface: dark ? const Color(0xFFD6D6D6) : kInk,
    onSurfaceVariant: dark ? const Color(0xFF9A9A9A) : const Color(0xFF5E5E5E),
    surfaceContainerHighest: dark ? const Color(0xFF1E1E1E) : const Color(0xFFECECE8),
  );
  final dialogShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(kDialogRadius));
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? Colors.black : const Color(0xFFF4F4F1),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: scheme.onSurface,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadius),
        side: BorderSide(color: dark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
      ),
    ),
    // Pencereler (dialog, saat seçici, alt sayfa, bildirim) daha yuvarlak
    dialogTheme: DialogThemeData(
      shape: dialogShape,
      backgroundColor: dark ? const Color(0xFF161616) : Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    timePickerTheme: TimePickerThemeData(shape: dialogShape),
    datePickerTheme: DatePickerThemeData(shape: dialogShape),
    bottomSheetTheme: BottomSheetThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(kDialogRadius))),
      backgroundColor: dark ? const Color(0xFF161616) : Colors.white,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: dark ? const Color(0xFF262626) : kInk,
      contentTextStyle: const TextStyle(color: Colors.white),
      actionTextColor: const Color(0xFFFF9C91),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? Colors.black : Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: accent.withValues(alpha: dark ? 0.28 : 0.22),
      iconTheme: WidgetStateProperty.resolveWith((s) =>
          IconThemeData(color: s.contains(WidgetState.selected) ? (dark ? accent : kInk) : null)),
    ),
    dividerColor: dark ? Colors.white12 : Colors.black12,
    chipTheme: ChipThemeData(
      selectedColor: accent.withValues(alpha: 0.28),
      side: BorderSide(color: dark ? Colors.white24 : Colors.black12),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : null),
    ),
  );
}

// Kaydırma sonunda "esneme" (stretch) efekti olmasın
class NoStretchScrollBehavior extends MaterialScrollBehavior {
  const NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const ClampingScrollPhysics();
}

// Küçük yazı rengi (tema uyumlu)
Color subColor(BuildContext context) => Theme.of(context).colorScheme.onSurfaceVariant;

// Kartların arka planı
Color cardColor(BuildContext context) => Theme.of(context).colorScheme.surface;

// ===============================================================
// ORTAK WIDGET'LAR
// ===============================================================

// Resmi gösterir. Dosya yoksa ya da yol boşsa renkli kutu + ikon gösterir.
class GlowImage extends StatelessWidget {
  final String path;
  final IconData icon;
  final double height;
  final double width;
  const GlowImage({
    super.key,
    required this.path,
    required this.icon,
    required this.height,
    this.width = double.infinity,
  });

  Widget _fallback() => Container(
        height: height,
        width: width,
        color: const Color(0xFF1A1A1A),
        child: Center(child: Icon(icon, size: 48, color: kAccent.withValues(alpha: 0.7))),
      );

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return _fallback();
    return Image.asset(
      path,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _fallback(),
    );
  }
}

// Resmin üstüne koyu geçiş (yazı okunsun diye)
class DarkOverlay extends StatelessWidget {
  const DarkOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black87],
        ),
      ),
    );
  }
}

// Başlık + açıklama satırı
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;
  final Color color;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.text,
    this.color = kAccent,
  });

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final c = light
        ? HSLColor.fromColor(color).withLightness(0.42).withSaturation(0.8).toColor()
        : color;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: c),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: c, fontSize: 13)),
                const SizedBox(height: 2),
                Text(text, style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BrandLogo extends StatelessWidget {
  final double size;
  const BrandLogo({super.key, this.size = 96});

  // Şeffaf zeminli logo: aydınlık ve karanlık temada siyah kutu görünmez
  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/images/logo_glyph.png', width: size, height: size, filterQuality: FilterQuality.high);
}

// Yuvarlak onay kutusu (tek dokunuş): piksel onay işaretli
class CheckCircle extends StatelessWidget {
  final bool done;
  final VoidCallback onTap;
  final double size;

  const CheckCircle({super.key, required this.done, required this.onTap, this.size = 30});

  @override
  Widget build(BuildContext context) => PixelCheck(done: done, onTap: onTap, size: size);
}
