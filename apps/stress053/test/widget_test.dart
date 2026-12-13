import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress053/main.dart';
import 'package:stress_stress053/store.dart';

void main() {
  testWidgets('renders the expense list with seeded data', (tester) async {
    await tester.pumpWidget(ExpenseTrackerApp(store: ExpenseStore()));
    await tester.pump();

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
