import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load11/main.dart';

void main() {
  testWidgets('app renders tip calculator and calculates a friendly result',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoadTestB2Load11App());

    expect(find.text('Tip Calculator'), findsOneWidget);
    expect(find.text('Bill amount'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '80.00');
    await tester.tap(find.byIcon(Icons.calculate));
    await tester.pumpAndSettle();

    expect(find.text('Your Tip'), findsOneWidget);
    expect(find.text('\$12.00'), findsOneWidget);
    expect(find.text('\$92.00'), findsOneWidget);
  });
}
