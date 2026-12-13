import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress049/recipe_box_app.dart';

void main() {
  testWidgets('shows the recipe list from the box', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Garlic Butter Pasta'), findsOneWidget);

    // Tapping a recipe opens the detail screen.
    await tester.tap(find.text('Garlic Butter Pasta'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}
