import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress064/main.dart';

void main() {
  testWidgets('recipe box smoke test: list screen renders with seeded recipes',
      (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Midnight Ramen'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
