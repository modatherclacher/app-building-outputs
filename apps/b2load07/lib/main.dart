import 'package:flutter/material.dart';

import 'store/todo_store.dart';
import 'ui/todo_list_screen.dart';

void main() {
  runApp(LoadTestB2Load07App(store: TodoStore.withSeedData()));
}

class LoadTestB2Load07App extends StatelessWidget {
  const LoadTestB2Load07App({super.key, required this.store});

  final TodoStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load07',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: TodoListScreen(store: store),
    );
  }
}
