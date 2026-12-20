import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_47_1/main.dart';
import 'package:load_47_1/screens/progress_screen.dart';
import 'package:load_47_1/screens/settings_screen.dart';
import 'package:load_47_1/screens/today_screen.dart';

void main() {
  testWidgets('empty state flow at 135%', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    Finder scrollableIn(Type screen) => find.descendant(
          of: find.byType(screen),
          matching: find.byType(Scrollable),
        ).first;

    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    // Reset today via settings.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Reset'), 250, scrollable: scrollableIn(SettingsScreen));
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text("Today's checklist reset."), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Clear'), 250, scrollable: scrollableIn(SettingsScreen));
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear').last);
    await tester.pumpAndSettle();
    expect(find.text('All habits cleared.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Start a daily habit'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit').last);
    await tester.pumpAndSettle();
    expect(find.text('Give this habit a name.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), 'Stretch');
    final Finder sheetScroll = find.descendant(
      of: find.byType(DraggableScrollableSheet),
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(find.widgetWithText(FilledButton, 'Add habit').last, 150, scrollable: sheetScroll);
    await tester.tap(find.text('🧘'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.widgetWithText(FilledButton, 'Add habit').last, 150, scrollable: sheetScroll);
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Stretch'), 250, scrollable: scrollableIn(TodayScreen));
    expect(find.text('Stretch'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Rename and delete.
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Daily stretch');
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Daily stretch'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete habit?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Start a daily habit'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress starts here'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
