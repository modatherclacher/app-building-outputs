import 'package:flutter/material.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('يبدأ التطبيق ويعرض شبكة المعرض وشريط التنقل', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('معرض صور'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
