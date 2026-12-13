import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress002/main.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
