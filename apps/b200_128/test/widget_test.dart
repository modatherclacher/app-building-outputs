import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_128/main.dart';

void main() {
  testWidgets('renders the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const ExpenseApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
