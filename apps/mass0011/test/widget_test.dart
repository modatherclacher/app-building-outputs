import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0011/main.dart';

void main() {
  testWidgets('renders the notes list screen with seeded notes',
      (tester) async {
    await tester.pumpWidget(const MassNotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Welcome to Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
