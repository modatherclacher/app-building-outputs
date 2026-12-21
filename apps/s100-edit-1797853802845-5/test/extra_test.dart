import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_5/main.dart';
import 'package:stress_5/widgets/habit_tile.dart';

void configurePhone(
  WidgetTester tester, {
  double textScale = 1.0,
  Brightness brightness = Brightness.light,
  Size size = const Size(360, 800),
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
}

void main() {
  testWidgets('phone layout stays clean at 135 percent in light mode', (
    tester,
  ) async {
    configurePhone(tester, textScale: 1.35);
    await tester.pumpWidget(const StressFiveApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(HabitTile), findsNWidgets(5));

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone layout stays clean at 135 percent in dark mode', (
    tester,
  ) async {
    configurePhone(
      tester,
      textScale: 1.35,
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(const StressFiveApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('checking, adding, editing, and removing habits works', (
    tester,
  ) async {
    configurePhone(tester);
    await tester.pumpWidget(const StressFiveApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Breathe for two minutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Breathe for two minutes'));
    await tester.pumpAndSettle();
    expect(find.text('One step in. Nice.'), findsOneWidget);

    await tester.ensureVisible(find.text('Add a habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a habit'));
    await tester.pumpAndSettle();
    expect(find.text('Add a daily habit'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Unplug for ten minutes',
    );
    await tester.ensureVisible(find.text('Add habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('Unplug for ten minutes'), findsOneWidget);
    expect(find.text('Habit added to your checklist.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Unplug for ten minutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unplug for ten minutes'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Unplug for twenty minutes',
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Unplug for twenty minutes'), findsOneWidget);
    expect(find.text('Habit updated.'), findsOneWidget);

    await tester.ensureVisible(find.text('Unplug for twenty minutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unplug for twenty minutes'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Remove habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove habit'));
    await tester.pumpAndSettle();
    expect(find.text('Unplug for twenty minutes'), findsNothing);
    expect(find.text('Habit removed from your list.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('narrow phone at 135 percent has no layout errors', (
    tester,
  ) async {
    configurePhone(
      tester,
      textScale: 1.35,
      size: const Size(320, 640),
    );
    await tester.pumpWidget(const StressFiveApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Add a habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a habit'));
    await tester.pumpAndSettle();
    expect(find.text('Add a daily habit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
