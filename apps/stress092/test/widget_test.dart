import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress092/main.dart';

void main() {
  testWidgets('app renders the daily checklist', (tester) async {
    await tester.pumpWidget(const StressStress092App());
    await tester.pumpAndSettle();

    expect(find.text('Daily Habits'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsAtLeastNWidgets(1));
  });

  testWidgets('tapping a checkbox marks the habit done', (tester) async {
    await tester.pumpWidget(const StressStress092App());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump();

    expect(find.text('Today: 1 of 4 checked off'), findsOneWidget);
  });
}
