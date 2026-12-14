import 'package:bound_b200_184/main.dart';
import 'package:bound_b200_184/widgets/recipe_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe box shows recipes and opens a detail screen', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.byType(RecipeCard), findsWidgets);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);

    await tester.tap(find.text('Fluffy Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Method'), findsOneWidget);
  });
}
