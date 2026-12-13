import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress084/main.dart';

void main() {
  testWidgets('recipe box renders the app and the recipe list', (tester) async {
    await tester.pumpWidget(const RecipeApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Garlic Butter Pasta'), findsOneWidget);
  });
}
