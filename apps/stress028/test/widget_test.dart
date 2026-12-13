import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress028/main.dart';

void main() {
  testWidgets('renders the app shell with an empty state', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Stress stress028'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('No expenses yet'), findsOneWidget);
  });
}
