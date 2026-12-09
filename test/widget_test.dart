// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_gravity_ball/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Gravity app starts with a playable menu',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'gravity_ball_high_score': 60,
    });
    await tester.pumpWidget(const GravityApp());
    await tester.pump();

    expect(find.text('Gravity Ball · Flutter'), findsOneWidget);
    expect(find.text('Gravity Ball'), findsOneWidget);
    expect(find.text('Jugar / continuar'), findsOneWidget);
    expect(find.text('Nivel: 1'), findsOneWidget);
    expect(find.text('Progreso del nivel'), findsOneWidget);
    expect(find.text('Récord: 60'), findsOneWidget);
    expect(find.textContaining('Z: 0.0 m/s²'), findsOneWidget);

    await tester.tap(find.text('Diagnóstico del sensor'));
    await tester.pump();
    expect(find.byType(Slider), findsOneWidget);
    expect(find.byTooltip('Calibrar punto neutro'), findsOneWidget);
  });

  testWidgets('keeps the active game when the app loses focus',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GravityApp());
    await tester.tap(find.text('Jugar / continuar'));
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('Jugar / continuar'), findsNothing);
    expect(find.text('Partida pausada'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Jugar / continuar'), findsNothing);
    expect(find.text('Partida pausada'), findsNothing);
  });
}
