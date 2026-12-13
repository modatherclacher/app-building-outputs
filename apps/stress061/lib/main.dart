import 'package:flutter/material.dart';

import 'notes_store.dart';
import 'screens/notes_screen.dart';

void main() {
  runApp(const StressNotesApp());
}

class StressNotesApp extends StatefulWidget {
  const StressNotesApp({super.key});

  @override
  State<StressNotesApp> createState() => _StressNotesAppState();
}

class _StressNotesAppState extends State<StressNotesApp> {
  final NotesStore _store = NotesStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress061',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: NotesScreen(store: _store),
    );
  }
}
