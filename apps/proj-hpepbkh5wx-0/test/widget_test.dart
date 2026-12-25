import 'package:flutter_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('storefront loads and shows the core shopping content',
      (tester) async {
    await tester.pumpWidget(const DigitalStoreApp());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('المتجر'), findsWidgets);
    expect(find.text('متجر الخدمات الرقمية'), findsOneWidget);
    expect(find.text('المنتجات المقترحة'), findsOneWidget);
  });
}
