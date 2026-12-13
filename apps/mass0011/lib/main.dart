import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_store.dart';

void main() {
  runApp(const MassNotesApp());
}

class MassNotesApp extends StatefulWidget {
  const MassNotesApp({super.key});

  @override
  State<MassNotesApp> createState() => _MassNotesAppState();
}

class _MassNotesAppState extends State<MassNotesApp> {
  final NotesStore _store = NotesStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0011',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: NotesListScreen(store: _store),
    );
  }
}
