import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';
import 'state/recipe_box_scope.dart';

void main() {
  runApp(MassApp(recipeBox: RecipeBox.seeded()));
}

class MassApp extends StatelessWidget {
  MassApp({super.key, RecipeBox? recipeBox})
      : recipeBox = recipeBox ?? RecipeBox.seeded();

  final RecipeBox recipeBox;

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(seedColor: Colors.teal);
    final darkScheme =
        ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark);

    return RecipeBoxScope(
      box: recipeBox,
      child: MaterialApp(
        title: 'Mass',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorScheme: lightScheme),
        darkTheme: ThemeData(useMaterial3: true, colorScheme: darkScheme),
        themeMode: ThemeMode.system,
        home: const RecipeListScreen(),
      ),
    );
  }
}
