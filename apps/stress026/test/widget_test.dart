import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress026/main.dart';

void main() {
  testWidgets('renders the notes list with a seeded note', (tester) async {
    await tester.pumpWidget(const StressStress026App());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
