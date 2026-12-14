import 'package:bound_b200_182/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the daily habit checklist', (tester) async {
    await tester.pumpWidget(const HabitApp());

    expect(find.text('BOUND'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 2L of water'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
