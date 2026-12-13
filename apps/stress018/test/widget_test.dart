import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress018/main.dart';

void main() {
  testWidgets('app renders with seeded expenses and total',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
  });
}
