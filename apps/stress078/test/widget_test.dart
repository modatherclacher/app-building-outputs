import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress078/main.dart';

void main() {
  testWidgets('smoke test: app renders expense list', (tester) async {
    await tester.pumpWidget(const ExpenseApp());

    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}
