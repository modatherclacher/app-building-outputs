import 'package:bound_b200_064/main.dart';
import 'package:bound_b200_064/screens/recipe_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the recipe list and opens a recipe detail', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Lemon Garlic Pasta'), findsOneWidget);

    await tester.tap(find.text('Lemon Garlic Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.byType(RecipeDetailScreen), findsOneWidget);
  });
}
