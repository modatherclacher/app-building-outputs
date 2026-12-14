import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_038/main.dart';

void main() {
  testWidgets('renders the expense tracker with seeded data', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Weekly groceries'), findsOneWidget);
  });
}
