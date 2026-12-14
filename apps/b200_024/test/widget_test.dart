import 'package:bound_b200_024/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe box opens on the recipe list', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('My Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);
  });
}
