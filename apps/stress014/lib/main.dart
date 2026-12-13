import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  late final RecipeBox _box = RecipeBox(seed: seedRecipes);

  @override
  Widget build(BuildContext context) {
    // The scope lives above MaterialApp so bottom sheets and dialogs
    // pushed on the root navigator can also read the RecipeBox.
    return RecipeBoxScope(
      notifier: _box,
      child: MaterialApp(
        title: 'Recipe Box',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
        themeMode: ThemeMode.system,
        home: const RecipeListScreen(),
      ),
    );
  }
}
