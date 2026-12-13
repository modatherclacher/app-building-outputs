import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress069/main.dart';

void main() {
  testWidgets('recipe box renders the list screen with seeded recipes',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressStress069App());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Garlic Pasta'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
