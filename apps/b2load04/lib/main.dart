import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'store.dart';

void main() => runApp(WorkoutLogApp(store: WorkoutStore()));

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key, required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load04',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }
}
