import 'package:bound_b200_096/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the notes list and adds a note', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Add note'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('titleField')), 'Groceries');
    await tester.enterText(
      find.byKey(const Key('bodyField')),
      'Milk and eggs',
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Milk and eggs'), findsOneWidget);
  });
}
