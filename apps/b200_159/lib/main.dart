import 'package:flutter/material.dart';

import 'data/recipe_store.dart';
import 'screens/recipe_list_screen.dart';

void main() => runApp(const RecipeBoxApp());

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  final RecipeStore _store = RecipeStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe Box',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE07A5F),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE07A5F),
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(store: _store),
    );
  }
}
