import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_b2load09/main.dart';

void main() {
  testWidgets('renders the first quiz question and its options',
      (tester) async {
    await tester.pumpWidget(const LoadTestB2Load09App());

    expect(find.byType(QuizPage), findsOneWidget);
    expect(find.text(quizQuestions[0].question), findsOneWidget);
    for (final option in quizQuestions[0].options) {
      expect(find.text(option), findsOneWidget);
    }
  });
}
