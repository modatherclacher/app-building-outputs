import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress045/main.dart';

void main() {
  testWidgets('shows the workout log with seeded exercises', (tester) async {
    await tester.pumpWidget(const StressStress045App());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('0 of 9 sets done'), findsOneWidget);
    expect(find.byType(FilterChip), findsNWidgets(9));
  });
}
