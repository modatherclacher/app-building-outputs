import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress014/main.dart';

void main() {
  testWidgets('recipe list renders and opens the detail screen',
      (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Classic Pancakes'), findsOneWidget);

    await tester.tap(find.text('Classic Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('1½ cups all-purpose flour'), findsOneWidget);
  });
}
