import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress039/main.dart';

void main() {
  testWidgets('recipe list renders seeded recipes', (tester) async {
    await tester.pumpWidget(const RecipeApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Golden Pancakes'), findsOneWidget);
  });
}
