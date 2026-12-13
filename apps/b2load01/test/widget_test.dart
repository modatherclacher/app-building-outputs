import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load01/main.dart';
import 'package:load_test_b2load01/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(LoadTestB2Load01App(store: HabitStore()));

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(3));
  });
}
