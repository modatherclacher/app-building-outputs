import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes/main.dart';

void main() {
  testWidgets('shows the notes home screen with search and sample notes', (
    tester,
  ) async {
    await tester.pumpWidget(const NotesApp());
    await tester.pumpAndSettle();

    expect(find.text('ملاحظات'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('أفكار لاجتماع الأسبوع'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
