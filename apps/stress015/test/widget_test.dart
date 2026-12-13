import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress015/main.dart';

void main() {
  testWidgets('renders the workout log home screen', (tester) async {
    await tester.pumpWidget(const StressStress015App());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
  });
}
