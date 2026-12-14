import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_057/main.dart';

void main() {
  testWidgets('shows the daily habit checklist', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text("Today's Habits"), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
