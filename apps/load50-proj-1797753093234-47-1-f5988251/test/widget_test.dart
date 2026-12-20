import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_47_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 done'), findsOneWidget);
  });
}
