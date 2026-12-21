import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_3/main.dart';
import 'package:stress_3/widgets/habit_tile.dart';

void main() {
  testWidgets('daily checklist renders and toggling a habit updates progress',
      (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('3 of 5 done'), findsOneWidget);
    expect(find.byType(TodayHabitTile), findsWidgets);

    final firstTile = find.byType(TodayHabitTile).first;
    await tester.ensureVisible(firstTile);
    await tester.pumpAndSettle();
    await tester.tap(firstTile);
    await tester.pumpAndSettle();

    expect(find.text('2 of 5 done'), findsOneWidget);
  });
}
