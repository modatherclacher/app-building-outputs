import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0049/main.dart';

void main() {
  testWidgets('recipe list renders seeded recipes', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.text('Mass'), findsOneWidget);
    expect(find.text('Honey Garlic Salmon'), findsOneWidget);
    expect(find.text('Creamy Mushroom Pasta'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsWidgets);
  });
}
