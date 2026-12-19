import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_0/main.dart';
import 'package:load_test_0/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    tester,
  ) async {
    final store = HabitStore(now: DateTime(2026, 12, 19, 9));
    addTearDown(store.dispose);

    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Mark all done'), findsOneWidget);

    await tester.tap(find.text('Read 20 minutes'));
    await tester.pumpAndSettle();

    expect(find.text('75%'), findsOneWidget);
    expect(find.text('3 of 4'), findsOneWidget);
  });
}
