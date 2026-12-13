import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress023/main.dart';

void main() {
  testWidgets('app builds and shows the expense list', (tester) async {
    await tester.pumpWidget(const StressStress023App());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
  });
}
