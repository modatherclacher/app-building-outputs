import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0026/main.dart';

void main() {
  testWidgets('app builds and shows the notes list screen', (tester) async {
    await tester.pumpWidget(const MassNotesApp());

    expect(find.byKey(const ValueKey('notes_list_scaffold')), findsOneWidget);
    expect(find.text('My Notes'), findsOneWidget);
  });
}
