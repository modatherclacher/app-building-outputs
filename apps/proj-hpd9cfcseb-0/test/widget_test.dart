import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows the library shell and core navigation', (tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مكتبتي'), findsWidgets);
    expect(find.text('المكتبة'), findsWidgets);
    expect(find.text('استمع'), findsWidgets);
    expect(find.text('رفوفي'), findsWidgets);
    expect(find.text('البحث'), findsWidgets);
  });
}
