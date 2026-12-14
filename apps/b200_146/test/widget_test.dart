import 'package:bound_b200_146/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('creates a note from the empty state', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addNoteButton')));
    await tester.pumpAndSettle();
    expect(find.text('New note'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('titleField')), 'Groceries');
    await tester.enterText(
      find.byKey(const Key('bodyField')),
      'Milk and eggs',
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.textContaining('Milk and eggs'), findsOneWidget);
  });
}
