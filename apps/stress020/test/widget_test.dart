import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress020/main.dart';

void main() {
  testWidgets('smoke test: workout log shell renders', (tester) async {
    await tester.pumpWidget(const StressStress020App());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
  });
}
