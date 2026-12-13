import 'package:flutter/material.dart';

import 'note.dart';
import 'notes_list_screen.dart';

void main() => runApp(const StressStress091App());

class StressStress091App extends StatelessWidget {
  const StressStress091App({super.key});

  @override
  Widget build(BuildContext context) {
    final store = NotesStore();
    return MaterialApp(
      title: 'Stress stress091',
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
  }
}
