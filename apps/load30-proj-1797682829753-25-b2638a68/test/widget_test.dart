import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_25/main.dart';
import 'package:load_test_25/state/habit_store.dart';
import 'package:load_test_25/widgets/habit_tile.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit',
      (WidgetTester tester) async {
    final store = HabitStore(now: DateTime(2026, 12, 19));
    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('3 of 5 habits done'), findsOneWidget);

    await tester.tap(find.byType(HabitTile).first);
    await tester.pumpAndSettle();

    expect(find.text('2 of 5 habits done'), findsOneWidget);

    await tester.tap(find.byType(HabitTile).first);
    await tester.pumpAndSettle();

    expect(find.text('3 of 5 habits done'), findsOneWidget);
  });
}
