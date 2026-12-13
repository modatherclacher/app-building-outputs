import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_store.dart';

void main() {
  runApp(const MassNotesApp());
}

class MassNotesApp extends StatelessWidget {
  const MassNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = NotesStore();
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Mass Notes',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorSchemeSeed: Colors.indigo,
          ),
          themeMode: ThemeMode.system,
          home: NotesListScreen(store: store),
        );
      },
    );
  }
}
