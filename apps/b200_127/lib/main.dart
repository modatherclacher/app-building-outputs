import 'package:flutter/material.dart';

import 'screens/habit_home.dart';

void main() => runApp(const BoundHabitsApp());

class BoundHabitsApp extends StatelessWidget {
  const BoundHabitsApp({super.key});

  static const Color _seed = Color(0xFF3F6B5C);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_127',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      home: const HabitHome(),
    );
  }
}
