import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_159/main.dart';

void main() {
  testWidgets('recipe box list renders with sample recipes', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);
    expect(find.byType(ListView), findsWidgets);
  });
}
