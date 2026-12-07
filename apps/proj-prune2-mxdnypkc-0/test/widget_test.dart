import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tip_splitter_two/main.dart';

void main() {
  testWidgets('smoke test: app renders core widgets and updates split',
      (tester) async {
    await tester.pumpWidget(const TipSplitterApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Tip Splitter'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);

    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();

    expect(find.textContaining(r'$57.50'), findsOneWidget);
  });
}
