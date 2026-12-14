import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_086/main.dart';
import 'package:bound_b200_086/notes_store.dart';

void main() {
  testWidgets('renders the empty notes list with an add button',
      (WidgetTester tester) async {
    await tester.pumpWidget(NotesApp(store: NotesStore()));

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
