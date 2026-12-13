import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress091/main.dart';

void main() {
  testWidgets('smoke test: app builds and shows the notes list',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressStress091App());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Welcome to Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
