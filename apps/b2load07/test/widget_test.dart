import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load07/main.dart';
import 'package:load_test_b2load07/store/todo_store.dart';

void main() {
  testWidgets('renders the todo list with seeded tasks', (tester) async {
    await tester.pumpWidget(
      LoadTestB2Load07App(store: TodoStore.withSeedData()),
    );

    expect(find.text('Load test b2load07'), findsOneWidget);
    expect(find.text('Ship the MVP'), findsOneWidget);
    expect(find.text('High'), findsWidgets);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
