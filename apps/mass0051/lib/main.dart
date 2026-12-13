import 'package:flutter/material.dart';

import 'notes_store.dart';
import 'screens/notes_list_screen.dart';

void main() {
  runApp(MassMass0051App(store: NotesStore()));
}

class MassMass0051App extends StatelessWidget {
  const MassMass0051App({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0051',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: NotesListScreen(store: store),
    );
  }
}
