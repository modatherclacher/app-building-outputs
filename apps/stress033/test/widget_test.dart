import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress033/main.dart';
import 'package:stress_stress033/store.dart';

void main() {
  testWidgets('app builds and shows the empty state', (tester) async {
    await tester.pumpWidget(StressStress033App(store: ExpenseStore()));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('No expenses yet.'), findsOneWidget);
  });
}
