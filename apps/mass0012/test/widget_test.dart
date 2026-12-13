import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0012/main.dart';

void main() {
  testWidgets('shows today checklist and toggles a habit', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.text('Mass mass0012'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.text('1 of 3 done today'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    expect(find.text('0 of 3 done today'), findsOneWidget);
  });
}
