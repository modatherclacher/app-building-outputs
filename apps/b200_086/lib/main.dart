import 'package:flutter/material.dart';

import 'notes_store.dart';
import 'screens/notes_list_screen.dart';

void main() => runApp(NotesApp(store: NotesStore()));

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    const seed = Colors.indigo;
    return MaterialApp(
      title: 'Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: NotesListScreen(store: store),
    );
  }
}
