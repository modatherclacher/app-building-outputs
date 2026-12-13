import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress005/home_screen.dart';
import 'package:stress_stress005/main.dart';
import 'package:stress_stress005/models.dart';

void main() {
  testWidgets('app renders and can log a set', (tester) async {
    final log = WorkoutLog()
      ..addExercise('Bench Press', 3, 10, 60);

    await tester.pumpWidget(WorkoutLogApp(log: log));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);

    await tester.tap(find.byType(FilterChip).first);
    await tester.pumpAndSettle();

    expect(find.text('1/3'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
