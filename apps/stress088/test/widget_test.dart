import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress088/main.dart';

void main() {
  testWidgets('renders the expense list shell', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total \$64.89'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
