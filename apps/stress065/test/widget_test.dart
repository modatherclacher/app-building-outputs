import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress065/main.dart';

void main() {
  testWidgets('renders the workout log with an empty state', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Stress stress065'), findsOneWidget);
    expect(find.textContaining('No exercises yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
