import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_50/app.dart';

void main() {
  for (final size in const [Size(320, 568), Size(360, 640), Size(390, 844)]) {
    testWidgets('layout at $size with 135% text', (tester) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.35;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const Stress50App());
      await tester.pumpAndSettle();

      final todayScroll = find.byType(CustomScrollView).first;
      await tester.scrollUntilVisible(
        find.text('Daily checklist'),
        150,
        scrollable: find.descendant(of: todayScroll, matching: find.byType(Scrollable)).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add a habit'));
      await tester.pumpAndSettle();
      expect(find.text('New habit'), findsOneWidget);
      final sheetScroll = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(SingleChildScrollView),
      );
      await tester.scrollUntilVisible(
        find.text('Create habit'),
        200,
        scrollable: find.descendant(of: sheetScroll, matching: find.byType(Scrollable)).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create habit'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Give your habit'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.checklist_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Habits'), findsWidgets);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      final progressScroll = find.byType(CustomScrollView).first;
      await tester.scrollUntilVisible(
        find.text('By habit'),
        250,
        scrollable: find.descendant(of: progressScroll, matching: find.byType(Scrollable)).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('By habit'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Meditate for 5 minutes'),
        250,
        scrollable: find.descendant(of: progressScroll, matching: find.byType(Scrollable)).first,
      );
      await tester.pumpAndSettle();
    });
  }
}
