import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress099/main.dart';

void main() {
  testWidgets('recipe box smoke test', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);

    await tester.tap(find.text('Fluffy Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}
