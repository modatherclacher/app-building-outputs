import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_023/main.dart';

void main() {
  testWidgets('renders the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('TOTAL SPENT'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}
