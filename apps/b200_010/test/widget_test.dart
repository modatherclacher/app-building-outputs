import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_010/main.dart';

void main() {
  testWidgets('shows the workout log home screen', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
  });
}
