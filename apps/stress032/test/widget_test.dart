import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress032/main.dart';

void main() {
  testWidgets('daily checklist renders seeded habits and toggles completion',
      (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Stress stress032'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump();

    expect(find.text('3 of 4 done today'), findsOneWidget);
  });
}
