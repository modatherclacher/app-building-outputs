import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress083/main.dart';

void main() {
  testWidgets('smoke test: expense overview renders with add button',
      (tester) async {
    await tester.pumpWidget(const ExpenseApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Add expense'), findsNothing);
  });
}
