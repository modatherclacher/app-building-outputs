import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_37_1/main.dart';
import 'package:load_37_1/state/habit_controller.dart';
import 'package:load_37_1/theme/app_theme.dart';

void configureSmall(WidgetTester tester, {double width = 360}) {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = 1.35;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('navigates to habits and progress at 135 percent',
      (tester) async {
    configureSmall(tester);
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Habits'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your rituals'), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('No screens after 10'), 250);
    await tester.pumpAndSettle();
    expect(find.text('No screens after 10'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Weekly rhythm'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Streaks'), 250);
    await tester.pumpAndSettle();
    expect(find.text('Streaks'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Best 7 days'), 250);
    await tester.pumpAndSettle();
    expect(find.text('Best 7 days'), findsOneWidget);
  });

  testWidgets('adds, edits, and deletes a habit', (tester) async {
    configureSmall(tester);
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Evening walk');
    await tester.enterText(find.byType(TextFormField).last, 'After dinner');
    final addButton = find.widgetWithText(FilledButton, 'Add habit');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text('Habit added'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Habits'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Drink more water',
    );
    final saveButton = find.widgetWithText(FilledButton, 'Save habit');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Habit saved'), findsOneWidget);
    expect(find.text('Drink more water'), findsOneWidget);

    await tester.tap(find.byTooltip('Habit options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete habit?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Habit deleted'), findsOneWidget);
    expect(find.text('Drink more water'), findsNothing);
  });

  testWidgets('works in dark mode and toggles a check in', (tester) async {
    configureSmall(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Check all'));
    expect(Theme.of(context).brightness, Brightness.dark);

    await tester.scrollUntilVisible(find.text('Read 10 pages'), 200);
    await tester.pumpAndSettle();
    expect(find.text('Read 10 pages'), findsOneWidget);
    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Daily checklist'), -250);
    await tester.pumpAndSettle();
    expect(find.text('2 of 4'), findsWidgets);
  });

  testWidgets('empty states fit on a narrow screen at 135 percent', (
    tester,
  ) async {
    configureSmall(tester, width: 320);
    final controller = HabitController.seeded();
    for (final habit in controller.habits) {
      controller.deleteHabit(habit.id);
    }
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: HabitShell(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A clear day'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New habit'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Habits'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing to tend yet'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Progress starts small'), findsOneWidget);
  });

  testWidgets('full app fits on a narrow screen at 135 percent', (
    tester,
  ) async {
    configureSmall(tester, width: 320);
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();
    expect(find.text('Check all'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Habits'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your rituals'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Weekly rhythm'), findsOneWidget);
  });
}
