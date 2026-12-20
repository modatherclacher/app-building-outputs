import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_45_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Your checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
