import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  late final RecipeBox _recipeBox;

  @override
  void initState() {
    super.initState();
    _recipeBox = RecipeBox();
  }

  @override
  void dispose() {
    _recipeBox.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_024',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(box: _recipeBox),
    );
  }
}
