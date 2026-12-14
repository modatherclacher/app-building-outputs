import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_135/main.dart';

void main() {
  testWidgets('workout log renders overview and sample workouts', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Training overview'), findsOneWidget);
    expect(find.text('Upper Body Strength'), findsOneWidget);
    expect(find.text('New workout'), findsOneWidget);
  });
}
