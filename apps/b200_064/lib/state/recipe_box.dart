import 'package:flutter/foundation.dart';

import '../data/recipe_repository.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? recipes})
      : _recipes = List<Recipe>.unmodifiable(recipes ?? seedRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  bool _favoritesOnly = false;

  List<Recipe> get allRecipes => _recipes;

  int get favoriteCount => _favoriteIds.length;

  String get query => _query;

  bool get favoritesOnly => _favoritesOnly;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  List<Recipe> get visibleRecipes {
    final String needle = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      if (_favoritesOnly && !_favoriteIds.contains(recipe.id)) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return recipe.name.toLowerCase().contains(needle) ||
          recipe.category.toLowerCase().contains(needle) ||
          recipe.description.toLowerCase().contains(needle) ||
          recipe.ingredients
              .any((String item) => item.toLowerCase().contains(needle));
    }).toList(growable: false);
  }

  Recipe? findById(String id) {
    for (final Recipe recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) {
      return;
    }
    _favoritesOnly = value;
    notifyListeners();
  }

  void clearFilters() {
    if (_query.isEmpty && !_favoritesOnly) {
      return;
    }
    _query = '';
    _favoritesOnly = false;
    notifyListeners();
  }
}
