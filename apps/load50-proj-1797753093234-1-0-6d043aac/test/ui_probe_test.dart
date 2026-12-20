import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_1_0/main.dart';
import 'package:load_1_0/state/habit_store.dart';

void main() {
  Future<void> configure(WidgetTester tester, Brightness brightness, {double scale = 1.35}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Finder activeScroll() => find.byType(Scrollable).hitTestable().first;

  Finder sheetScroll() => find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );

  Future<void> revealInSheet(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 120, scrollable: sheetScroll().first);
    await tester.pumpAndSettle();
  }

  Finder inActive(Finder matching) {
    return find.descendant(
      of: find.byType(CustomScrollView).hitTestable(),
      matching: matching,
    );
  }

  Future<void> scrollDown(WidgetTester tester, double amount) async {
    await tester.drag(find.byType(CustomScrollView).hitTestable(), Offset(0, -amount));
    await tester.pumpAndSettle();
  }

  Future<void> scrollToTop(WidgetTester tester) async {
    final state = tester.state<ScrollableState>(activeScroll());
    state.position.jumpTo(0);
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 120, scrollable: activeScroll());
    await tester.pumpAndSettle();
  }

  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets('full flow at 135% ${brightness.name}', (tester) async {
      await configure(tester, brightness);
      await tester.pumpWidget(const LoadOneZeroApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('About Load 1-0'));
      await tester.pumpAndSettle();
      expect(find.text('Win the day, 1-0'), findsOneWidget);
      await tester.tap(find.text("Let's go"));
      await tester.pumpAndSettle();

      await reveal(tester, inActive(find.text('New habit')));
      await tester.tap(inActive(find.text('New habit')));
      await tester.pumpAndSettle();
      expect(find.text('Choose an icon'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Evening walk');
      await revealInSheet(tester, find.byTooltip('Read'));
      await tester.tap(find.byTooltip('Read'));
      await revealInSheet(tester, find.byTooltip('Teal'));
      await tester.tap(find.byTooltip('Teal'));
      await revealInSheet(tester, find.text('Add to checklist'));
      await tester.tap(find.text('Add to checklist'));
      await tester.pumpAndSettle();
      await reveal(tester, inActive(find.text('Evening walk')));
      expect(inActive(find.text('Evening walk')), findsOneWidget);

      await tester.tap(find.byIcon(Icons.checklist_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Shape your routine'), findsOneWidget);
      await reveal(tester, inActive(find.byTooltip('Options for Morning stretch')));
      await tester.tap(find.byTooltip('Options for Morning stretch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete habit'));
      await tester.pumpAndSettle();
      expect(find.text('Delete habit?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Morning stretch deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Your last 7 days'), findsOneWidget);
      await reveal(tester, inActive(find.text('Habit consistency')));
      await scrollDown(tester, 700);
      await scrollDown(tester, 700);
      await scrollDown(tester, 700);

      await scrollToTop(tester);
      await reveal(tester, inActive(find.textContaining('Weekly goal:')));
      await tester.tap(inActive(find.textContaining('Weekly goal:')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('90%').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('90%').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save goal'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Weekly goal: 90%'), findsOneWidget);
    });
  }

  testWidgets('empty state flow at 135% light', (tester) async {
    await configure(tester, Brightness.light);
    final store = HabitStore.empty(today: DateTime(2026, 12, 20));
    await tester.pumpWidget(LoadOneZeroApp(store: store));
    await tester.pumpAndSettle();
    await reveal(tester, inActive(find.text('Start with one small habit')));
    expect(find.text('Start with one small habit'), findsOneWidget);
    await tester.ensureVisible(inActive(find.text('Create your first habit')));
    await tester.pumpAndSettle();
    await tester.tap(inActive(find.text('Create your first habit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Stretch');
    await revealInSheet(tester, find.text('Add to checklist'));
    await tester.tap(find.text('Add to checklist'));
    await tester.pumpAndSettle();
    await reveal(tester, inActive(find.text('Stretch')));
    expect(inActive(find.text('Stretch')), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Stretch'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await reveal(tester, inActive(find.text('Seven-day rhythm')));
    expect(find.text('Seven-day rhythm'), findsOneWidget);
  });
}
