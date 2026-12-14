import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_020/main.dart';

void main() {
  testWidgets('shows the active workout log', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutApp());
    await tester.pumpAndSettle();

    expect(find.text('Rep Log'), findsOneWidget);
    expect(find.text('Deadlift'), findsOneWidget);
    expect(find.text('Add set'), findsWidgets);
  });
}
