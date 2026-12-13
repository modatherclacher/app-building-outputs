import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

const List<Recipe> defaultRecipes = [
  Recipe(
    id: 'pancakes',
    title: 'Golden Pancakes',
    emoji: '🥞',
    description:
        'Fluffy weekend pancakes with a golden crust. Serve with syrup and berries.',
    minutes: 25,
    servings: 4,
    ingredients: [
      '2 cups all-purpose flour',
      '2 tbsp sugar',
      '2 eggs',
      '1 ¾ cups milk',
      '2 tsp baking powder',
      'Butter for the pan',
    ],
    steps: [
      'Whisk the dry ingredients in a large bowl.',
      'Beat in the eggs and milk until smooth.',
      'Ladle batter onto a hot buttered pan.',
      'Flip when bubbles form, cook until golden.',
    ],
  ),
  Recipe(
    id: 'pasta',
    title: 'Garlic Tomato Pasta',
    emoji: '🍝',
    description: 'A weeknight classic: al dente pasta tossed in a garlicky tomato sauce.',
    minutes: 30,
    servings: 2,
    ingredients: [
      '200 g spaghetti',
      '4 cloves garlic, sliced',
      '1 can crushed tomatoes',
      'Olive oil',
      'Fresh basil',
      'Grated parmesan',
    ],
    steps: [
      'Boil the pasta in salted water until al dente.',
      'Sizzle the garlic in olive oil until fragrant.',
      'Add tomatoes and simmer for 10 minutes.',
      'Toss pasta in the sauce, finish with basil and parmesan.',
    ],
  ),
  Recipe(
    id: 'salad',
    title: 'Crisp Garden Salad',
    emoji: '🥗',
    description: 'A crunchy, refreshing side salad with a simple lemon vinaigrette.',
    minutes: 10,
    servings: 2,
    ingredients: [
      'Mixed lettuce',
      'Cherry tomatoes, halved',
      'Cucumber, sliced',
      'Red onion, thinly sliced',
      'Olive oil and lemon juice',
    ],
    steps: [
      'Rinse and dry the greens and vegetables.',
      'Toss everything in a large bowl.',
      'Whisk oil and lemon, season, and drizzle over the salad.',
    ],
  ),
  Recipe(
    id: 'curry',
    title: 'Coconut Chickpea Curry',
    emoji: '🍛',
    description: 'A cozy one-pot curry that comes together in under 40 minutes.',
    minutes: 35,
    servings: 4,
    ingredients: [
      '2 cans chickpeas, drained',
      '1 can coconut milk',
      '1 onion, diced',
      '2 tbsp curry powder',
      'Spinach, a couple of handfuls',
      'Cooked rice, to serve',
    ],
    steps: [
      'Sauté the onion until soft and golden.',
      'Stir in the curry powder for one minute.',
      'Add chickpeas and coconut milk, simmer 20 minutes.',
      'Wilt in the spinach and serve over rice.',
    ],
  ),
];

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe> seed = const []}) : _recipes = List.of(seed);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = {};

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? recipeById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    _favoriteIds.remove(id);
    notifyListeners();
  }
}
