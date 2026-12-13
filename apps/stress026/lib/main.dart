import 'package:flutter/material.dart';

import 'notes_list_screen.dart';
import 'notes_store.dart';

void main() {
  runApp(const StressStress026App());
}

class StressStress026App extends StatefulWidget {
  const StressStress026App({super.key});

  @override
  State<StressStress026App> createState() => _StressStress026AppState();
}

class _StressStress026AppState extends State<StressStress026App> {
  final NotesStore _store = NotesStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress026',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: NotesScope(store: _store, child: const NotesListScreen()),
    );
  }
}
