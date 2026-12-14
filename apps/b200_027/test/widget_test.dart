import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_027/main.dart';

void main() {
  testWidgets('shows the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('Bound'), findsOneWidget);
  });
}
