import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0032/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const MassMass0032App());

    expect(find.text('Mass mass0032'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('Move for 30 minutes'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.textContaining('habits done today'), findsOneWidget);
  });
}
