import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0051/main.dart';
import 'package:mass_mass0051/notes_store.dart';

void main() {
  testWidgets('renders the notes list screen', (tester) async {
    await tester.pumpWidget(MassMass0051App(store: NotesStore()));

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet.'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
