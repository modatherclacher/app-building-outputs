import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load18/main.dart';

void main() {
  testWidgets('app builds and shows the invoice list', (tester) async {
    await tester.pumpWidget(const InvoiceApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Invoices'), findsOneWidget);
    expect(find.text('Acme Corp'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
