import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress061/main.dart';

void main() {
  testWidgets('renders the notes list with the seed note', (WidgetTester tester) async {
    await tester.pumpWidget(const StressNotesApp());

    expect(find.text('Stress stress061'), findsOneWidget);
    expect(find.text('Welcome to your notes'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
