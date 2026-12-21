import 'package:flutter/material.dart';

import 'src/app_theme.dart';
import 'src/habit_store.dart';
import 'src/home_shell.dart';

void main() {
  runApp(const Stress82App());
}

class Stress82App extends StatefulWidget {
  const Stress82App({super.key});

  @override
  State<Stress82App> createState() => _Stress82AppState();
}

class _Stress82AppState extends State<Stress82App> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 82',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
