import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const LoadOneZeroApp());
}

class LoadOneZeroApp extends StatefulWidget {
  const LoadOneZeroApp({super.key, this.store});

  final HabitStore? store;

  @override
  State<LoadOneZeroApp> createState() => _LoadOneZeroAppState();
}

class _LoadOneZeroAppState extends State<LoadOneZeroApp> {
  HabitStore? _ownedStore;

  HabitStore get _store => widget.store ?? (_ownedStore ??= HabitStore.seeded());

  @override
  void dispose() {
    _ownedStore?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 1-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
