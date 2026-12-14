import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowcheck/main.dart';
import 'package:glowcheck/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Logo açılır, sonra rutin türü seçimi gelir', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await app.init();
    await tester.pumpWidget(const GlowCheckApp());
    expect(find.text('GLOW CHECK'), findsOneWidget);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(find.text('Ne takip etmek istersin?'), findsOneWidget);
    expect(find.text('Fitness'), findsOneWidget);
    expect(find.text('Cilt Bakımı'), findsOneWidget);
    expect(find.text('Kişisel Rutin'), findsOneWidget);
  });
}
