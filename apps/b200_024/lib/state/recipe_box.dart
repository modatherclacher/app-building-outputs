import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? initialRecipes})
      : _recipes = List<Recipe>.of(initialRecipes ?? starterRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = {};

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }
}
