import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress022/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress stress022'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.textContaining('done today'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
