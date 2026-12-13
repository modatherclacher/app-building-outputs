import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'state/habit_store.dart';

void main() {
  runApp(LoadTestB2Load01App(store: HabitStore()));
}

class LoadTestB2Load01App extends StatelessWidget {
  const LoadTestB2Load01App({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomePage(store: store),
    );
  }
}
