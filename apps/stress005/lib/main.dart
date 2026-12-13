import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'models.dart';

void main() {
  runApp(WorkoutLogApp(log: WorkoutLog()));
}

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key, required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(log: log),
    );
  }
}
