import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress070/main.dart';

void main() {
  testWidgets('workout log renders home screen with seeded exercise', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Exercises'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
