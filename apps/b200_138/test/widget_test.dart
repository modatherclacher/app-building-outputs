import 'package:bound_b200_138/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the expense tracker', (tester) async {
    await tester.pumpWidget(const BoundExpenseApp());

    expect(find.text('Bound b200_138'), findsOneWidget);
    expect(find.text('Recent expenses'), findsOneWidget);
    expect(find.text('Add expense'), findsWidgets);
  });
}
