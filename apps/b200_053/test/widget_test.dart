import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_053/main.dart';

void main() {
  testWidgets('expense tracker renders its core widgets', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
