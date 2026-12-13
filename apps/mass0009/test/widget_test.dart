import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0009/main.dart';
import 'package:mass_mass0009/state/recipe_box.dart';

void main() {
  testWidgets('recipe list renders the seeded recipes', (tester) async {
    await tester.pumpWidget(MassApp(recipeBox: RecipeBox.seeded()));
    await tester.pump();

    expect(find.text('Mass'), findsOneWidget);
    expect(find.text('Hearty Lentil Soup'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
