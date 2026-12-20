import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_33_1/app.dart';
import 'package:load_33_1/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (
    WidgetTester tester,
  ) async {
    final HabitStore store = HabitStore(today: DateTime(2026, 12, 20));
    addTearDown(store.dispose);

    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);

    await tester.ensureVisible(find.text('Drink 8 glasses of water'));
    await tester.pumpAndSettle();
    final int before = store.countCompleted(
      store.habitsForDay(store.today),
      store.today,
    );
    await tester.tap(find.text('Drink 8 glasses of water'));
    await tester.pumpAndSettle();
    final int after = store.countCompleted(
      store.habitsForDay(store.today),
      store.today,
    );

    expect(after, before + 1);
  });
}
