import 'package:fastbrowser/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FastBrowser opens on its home browser shell', (tester) async {
    await tester.pumpWidget(const FastBrowserApp());
    await tester.pump();

    expect(find.text('FastBrowser'), findsOneWidget);
    expect(find.byKey(const Key('address_field')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Browse fast. Keep the quiet.'), findsOneWidget);
  });
}
