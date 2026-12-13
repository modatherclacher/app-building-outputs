import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_store.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatefulWidget {
  const StressApp({super.key});

  @override
  State<StressApp> createState() => _StressAppState();
}

class _StressAppState extends State<StressApp> {
  final NotesStore _store = NotesStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress051',
      debugShowCheckedModeBanner: false,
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
      home: NotesListScreen(store: _store),
    );
  }
}
