import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_127/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BoundHabitsApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Meditate'), findsOneWidget);
  });
}
