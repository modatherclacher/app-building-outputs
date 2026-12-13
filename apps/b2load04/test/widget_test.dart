import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load04/main.dart';
import 'package:load_test_b2load04/store.dart';

void main() {
  testWidgets('renders the workout log with seeded exercises', (tester) async {
    await tester.pumpWidget(WorkoutLogApp(store: WorkoutStore()));

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
