import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_43/app.dart';

void main() {
  testWidgets('shows the daily checklist and logs a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('2 of 4 done'), findsOneWidget);

    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 4 done'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
  });
}
