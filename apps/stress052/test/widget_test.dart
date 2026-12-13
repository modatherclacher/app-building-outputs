import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress052/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress stress052'), findsOneWidget);
    expect(find.textContaining('done today'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
