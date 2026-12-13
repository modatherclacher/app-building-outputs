import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'workout_log.dart';

void main() {
  runApp(const StressStress015App());
}

class StressStress015App extends StatefulWidget {
  const StressStress015App({super.key});

  @override
  State<StressStress015App> createState() => _StressStress015AppState();
}

class _StressStress015AppState extends State<StressStress015App> {
  final WorkoutLog _log = WorkoutLog();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress015',
      theme: ThemeData(useMaterial3: true),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomeScreen(log: _log),
    );
  }
}
