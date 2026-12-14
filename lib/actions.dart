import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game.dart';
import 'models.dart';
import 'pixel.dart';
import 'state.dart';

// Greeting: saate göre selam
String greeting() {
  final h = DateTime.now().hour;
  if (h >= 5 && h < 11) return 'Günaydın';
  if (h >= 11 && h < 17) return 'Tünaydın';
  if (h >= 17 && h < 22) return 'İyi akşamlar';
  return 'İyi geceler';
}

String progressMessage(int done, int total) {
  if (total == 0) return 'İlk rutinini ekle, gerisi kolay!';
  if (done == 0) return 'Haydi başlayalım, tek dokunuş yeter!';
  if (done == total) return 'Muhteşem! Bugünün yıldızı sensin';
  if (done / total < 0.5) return 'Güzel bir başlangıç, devam et!';
  return 'Az kaldı, harika gidiyorsun!';
}

// Tek dokunuşla rutini onayla / geri al (geri alma seçeneğiyle)
void toggleRoutine(BuildContext context, Routine r) {
  final nowDone = !r.isDone;
  final before = app.level;
  HapticFeedback.mediumImpact();
  final gained = app.setRoutineDone(r, nowDone);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  if (nowDone) {
    if (gained > 0) showPixelCelebration(context, '+$gained XP');
    final up = app.level > before;
    messenger.showSnackBar(SnackBar(
      content: Text(up ? 'SEVİYE ATLADIN! Seviye ${app.level}' : '${r.name} tamam ✓'),
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(label: 'GERİ AL', onPressed: () => app.setRoutineDone(r, false)),
    ));
  }
}

String xpLabel() => '${app.levelXp}/${app.levelNeed} XP';
String levelName() => 'SEV ${app.level} · ${levelTitle(app.level)}';

// Detay sayfasında adım onayı: son adım rutini bitirirse XP kutlaması
void toggleStepUi(BuildContext context, Routine r, int i) {
  HapticFeedback.selectionClick();
  final gained = app.toggleStep(r, i);
  if (gained > 0) showPixelCelebration(context, '+$gained XP');
}
