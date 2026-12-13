import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress058/main.dart';

void main() {
  testWidgets('renders the expense tracker home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('No expenses yet. Tap "Add expense".'), findsOneWidget);
  });
}
