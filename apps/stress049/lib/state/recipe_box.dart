import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe> seed = seedRecipes}) : _recipes = List.of(seed);

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List.unmodifiable(_recipes);
  List<Recipe> get favorites =>
      List.unmodifiable(_recipes.where((r) => r.isFavorite));

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void addRecipe({
    required String title,
    required String category,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.insert(
      0,
      Recipe(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        category: category.trim().isEmpty ? 'Uncategorized' : category.trim(),
        ingredients: ingredients,
        steps: steps,
      ),
    );
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(
      isFavorite: !_recipes[index].isFavorite,
    );
    notifyListeners();
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
