import 'package:bound_b200_174/main.dart';
import 'package:bound_b200_174/screens/recipe_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the recipe box with seeded recipes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.byType(RecipeListScreen), findsOneWidget);
    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);
  });
}
