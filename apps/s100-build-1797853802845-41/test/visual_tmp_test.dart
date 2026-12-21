import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_41/app.dart';

void main() {
  testWidgets('visual today', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const Stress41App());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Stress41App),
      matchesGoldenFile('goldens/today.png'),
    );
  });

  testWidgets('visual habits', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const Stress41App());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Habits').last);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Stress41App),
      matchesGoldenFile('goldens/habits.png'),
    );
  });

  testWidgets('visual progress', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const Stress41App());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Stress41App),
      matchesGoldenFile('goldens/progress.png'),
    );
  });

  testWidgets('visual add sheet', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const Stress41App());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Stress41App),
      matchesGoldenFile('goldens/add.png'),
    );
  });
}
