import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_018/main.dart';

void main() {
  testWidgets('shows the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}
