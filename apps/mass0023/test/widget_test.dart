import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0023/main.dart';
import 'package:mass_mass0023/state/expense_store.dart';

void main() {
  testWidgets('renders the expense list with seeded data', (tester) async {
    await tester.pumpWidget(ExpenseTrackerApp(store: ExpenseStore()));
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);
  });
}
