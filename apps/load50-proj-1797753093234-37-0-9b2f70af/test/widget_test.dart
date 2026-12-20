import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_37_0/main.dart';

void main() {
  testWidgets('renders the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Your checklist'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
