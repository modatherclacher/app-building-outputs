import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_132/main.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('1 of 4 complete'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pump();

    expect(find.text('2 of 4 complete'), findsOneWidget);
  });
}
