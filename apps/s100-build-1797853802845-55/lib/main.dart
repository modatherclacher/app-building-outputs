import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';
import 'widgets/habit_scope.dart';

void main() {
  runApp(const Stress55App());
}

class Stress55App extends StatefulWidget {
  const Stress55App({super.key});

  @override
  State<Stress55App> createState() => _Stress55AppState();
}

class _Stress55AppState extends State<Stress55App> {
  late final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      store: _store,
      child: MaterialApp(
        title: 'Stress 55',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
