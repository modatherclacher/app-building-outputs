import 'package:flutter/material.dart';

import 'home_page.dart';
import 'store.dart';

void main() {
  runApp(StressStress033App(store: ExpenseStore()));
}

class StressStress033App extends StatelessWidget {
  const StressStress033App({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress033',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomePage(store: store),
    );
  }
}
