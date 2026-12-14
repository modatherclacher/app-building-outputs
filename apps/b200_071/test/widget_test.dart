import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_071/main.dart';
import 'package:bound_b200_071/screens/note_editor_screen.dart';
import 'package:bound_b200_071/screens/notes_list_screen.dart';

void main() {
  testWidgets('can create a note from the list screen', (tester) async {
    await tester.pumpWidget(const NotesApp());
    await tester.pumpAndSettle();

    expect(find.byType(NotesListScreen), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(NoteEditorScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Grocery list');
    await tester.enterText(find.byType(TextField).last, 'Milk and eggs');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    expect(find.byType(NotesListScreen), findsOneWidget);
    expect(find.text('Grocery list'), findsOneWidget);
    expect(find.text('No notes yet'), findsNothing);
  });
}
