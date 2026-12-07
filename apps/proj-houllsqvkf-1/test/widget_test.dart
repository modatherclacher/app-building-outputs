import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('app builds and shows balance, accounts and navigation',
      (tester) async {
    await tester.pumpWidget(const BankApp());
    await tester.pumpAndSettle();

    expect(find.text('تطبيق بنكي متكامل'), findsOneWidget);
    expect(find.text('الرصيد الإجمالي'), findsOneWidget);
    expect(find.text('حساباتي'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
