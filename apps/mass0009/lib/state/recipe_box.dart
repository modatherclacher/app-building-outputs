import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

/// In-memory source of truth for every recipe in the box.
class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe> seed = const []}) : _recipes = List.of(seed);

  /// Creates a box pre-filled with a handful of starter recipes.
  factory RecipeBox.seeded() => RecipeBox(seed: seedRecipes);

  final List<Recipe> _recipes;

  static const List<Recipe> seedRecipes = [
    Recipe(
      id: 'hearty-lentil-soup',
      title: 'Hearty Lentil Soup',
      emoji: '🍲',
      description:
          'A cozy one-pot soup that simmers into something far bigger '
          'than the sum of its pantry staples.',
      minutes: 45,
      servings: 4,
      ingredients: [
        '1 cup brown lentils, rinsed',
        '1 yellow onion, diced',
        '2 carrots, sliced',
        '3 cloves garlic, minced',
        '6 cups vegetable stock',
        '1 tsp ground cumin',
        '2 tbsp olive oil',
        'Salt and black pepper to taste',
      ],
      steps: [
        'Heat the olive oil in a large pot over medium heat.',
        'Sweat the onion and carrots for 5 minutes, then add the garlic and cumin.',
        'Stir in the lentils and stock, then bring everything to a boil.',
        'Simmer uncovered for 25 minutes, until the lentils are tender.',
        'Season with salt and pepper and serve hot.',
      ],
    ),
    Recipe(
      id: 'citrus-avocado-salad',
      title: 'Citrus Avocado Salad',
      emoji: '🥗',
      description:
          'A bright no-cook salad that balances creamy avocado with '
          'sharp citrus and a crunchy finish.',
      minutes: 15,
      servings: 2,
      ingredients: [
        '2 ripe avocados, sliced',
        '2 oranges, segmented',
        '4 cups mixed greens',
        '1/4 red onion, thinly sliced',
        '3 tbsp olive oil',
        '1 tbsp lemon juice',
        'Pinch of flaky salt',
      ],
      steps: [
        'Whisk the olive oil, lemon juice, and salt into a quick dressing.',
        'Toss the greens with most of the dressing.',
        'Layer on the avocado, oranges, and red onion.',
        'Drizzle with the remaining dressing and finish with flaky salt.',
      ],
    ),
    Recipe(
      id: 'garlic-butter-pasta',
      title: 'Garlic Butter Pasta',
      emoji: '🍝',
      description:
          'Weeknight comfort food: glossy noodles coated in garlic butter '
          'and a snow of parmesan.',
      minutes: 25,
      servings: 3,
      ingredients: [
        '12 oz spaghetti',
        '4 tbsp butter',
        '4 cloves garlic, thinly sliced',
        '1/2 cup grated parmesan',
        '1/4 tsp red pepper flakes',
        '2 tbsp chopped parsley',
      ],
      steps: [
        'Boil the spaghetti in well-salted water until al dente. '
            'Reserve a cup of pasta water.',
        'Melt the butter in a wide pan and toast the garlic with the '
            'pepper flakes until golden.',
        'Add the pasta, a splash of pasta water, and the parmesan; '
            'toss until glossy.',
        'Finish with parsley and extra parmesan.',
      ],
    ),
    Recipe(
      id: 'quick-miso-ramen',
      title: 'Quick Miso Ramen',
      emoji: '🍜',
      description:
          'A shortcut ramen built on a rich miso broth, soft eggs, and '
          'whatever vegetables are on hand.',
      minutes: 35,
      servings: 2,
      ingredients: [
        '2 portions ramen noodles',
        '4 cups chicken or vegetable stock',
        '2 tbsp white miso paste',
        '1 tsp soy sauce',
        '2 eggs',
        '1 cup baby spinach',
        '2 scallions, sliced',
      ],
      steps: [
        'Soft-boil the eggs for 7 minutes, then peel and halve them.',
        'Warm the stock, then whisk in the miso and soy sauce off the heat.',
        'Cook the noodles, then divide them between two bowls.',
        'Ladle over the broth and top with spinach, eggs, and scallions.',
      ],
    ),
    Recipe(
      id: 'chocolate-mug-cake',
      title: 'Chocolate Mug Cake',
      emoji: '🍰',
      description:
          'A single-serving chocolate cake that goes from craving to '
          'dessert in ten minutes flat.',
      minutes: 10,
      servings: 1,
      ingredients: [
        '4 tbsp flour',
        '4 tbsp sugar',
        '2 tbsp cocoa powder',
        '3 tbsp milk',
        '2 tbsp neutral oil',
        'A pinch of baking soda',
        'Chocolate chips for the top',
      ],
      steps: [
        'Whisk the dry ingredients together in a large mug.',
        'Stir in the milk and oil until smooth.',
        'Scatter chocolate chips on top.',
        'Microwave for 70-90 seconds and eat warm.',
      ],
    ),
  ];

  /// An unmodifiable view of every recipe currently in the box.
  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.add(recipe);
    notifyListeners();
  }

  void delete(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}
