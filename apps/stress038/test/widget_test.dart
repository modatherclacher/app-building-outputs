import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress038/main.dart';

void main() {
  testWidgets('renders the expense list with a total', (WidgetTester tester) async {
    await tester.pumpWidget(const StressStress038App());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Team lunch'), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);
  });
}
