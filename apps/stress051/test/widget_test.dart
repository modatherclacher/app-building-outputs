import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress051/main.dart';

void main() {
  testWidgets('renders the notes list screen', (WidgetTester tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.textContaining('No notes yet'), findsOneWidget);
  });
}
