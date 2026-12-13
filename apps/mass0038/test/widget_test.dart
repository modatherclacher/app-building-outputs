import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0038/main.dart';

void main() {
  testWidgets('home screen renders with summary and empty state',
      (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('No expenses yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
