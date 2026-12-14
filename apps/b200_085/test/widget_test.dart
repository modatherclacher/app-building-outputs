import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_085/main.dart';

void main() {
  testWidgets('workout log renders seeded sessions', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
    expect(find.byIcon(Icons.fitness_center), findsWidgets);
  });
}
