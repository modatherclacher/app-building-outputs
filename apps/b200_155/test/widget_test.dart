import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_155/main.dart';

void main() {
  testWidgets('workout log shows seeded exercises and summary', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Pull-up'), findsOneWidget);
    expect(find.text('Exercises'), findsWidgets);
  });
}
