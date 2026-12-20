import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_42_1/main.dart';

void main() {
  testWidgets('renders the daily checklist smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
