import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'habit_tracker.dart';
import 'home_shell.dart';

void main() => runApp(const Stress47App());

class Stress47App extends StatefulWidget {
  const Stress47App({super.key});

  @override
  State<Stress47App> createState() => _Stress47AppState();
}

class _Stress47AppState extends State<Stress47App> {
  late final HabitTracker _tracker;

  @override
  void initState() {
    super.initState();
    _tracker = HabitTracker.seeded();
  }

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      tracker: _tracker,
      child: MaterialApp(
        title: 'Stress 47',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
