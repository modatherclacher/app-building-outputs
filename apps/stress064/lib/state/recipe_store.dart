import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

/// In-memory source of truth for every recipe in the box.
class RecipeStore extends ChangeNotifier {
  RecipeStore() {
    _recipes.addAll(_seedRecipes);
  }

  final List<Recipe> _recipes = <Recipe>[];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  List<Recipe> get favorites =>
      List.unmodifiable(_recipes.where((recipe) => recipe.isFavorite));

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
    if (index == -1) {
      return;
    }
    _recipes[index] =
        _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }

  static const List<Recipe> _seedRecipes = [
    Recipe(
      id: 'seed-ramen',
      title: 'Midnight Ramen',
      emoji: '🍜',
      description:
          'A 25-minute upgrade to instant ramen: rich broth, jammy egg, and plenty of scallions.',
      minutes: 25,
      servings: 2,
      isFavorite: true,
      ingredients: [
        '2 packs instant ramen noodles',
        '4 cups chicken or vegetable stock',
        '2 eggs',
        '2 cloves garlic, minced',
        '1 tbsp soy sauce',
        '1 tsp toasted sesame oil',
        '2 scallions, sliced',
        '1 sheet nori',
      ],
      steps: [
        'Warm the stock with the garlic and soy sauce, then keep it at a gentle simmer.',
        'Soft-boil the eggs for 6 minutes, chill in cold water, peel, and halve.',
        'Cook the noodles according to the package and divide between two bowls.',
        'Ladle the hot broth over the noodles and add the eggs.',
        'Finish with scallions, sesame oil, and a sheet of nori.',
      ],
    ),
    Recipe(
      id: 'seed-pancakes',
      title: 'Sunday Pancakes',
      emoji: '🥞',
      description:
          'Fluffy buttermilk pancakes that come together in one bowl before the coffee finishes brewing.',
      minutes: 20,
      servings: 4,
      isFavorite: true,
      ingredients: [
        '2 cups all-purpose flour',
        '2 tbsp sugar',
        '1 tbsp baking powder',
        '0.5 tsp salt',
        '2 cups buttermilk',
        '2 eggs',
        '2 tbsp melted butter, plus more for the pan',
        'Maple syrup, for serving',
      ],
      steps: [
        'Whisk the flour, sugar, baking powder, and salt in a large bowl.',
        'In a second bowl, whisk the buttermilk, eggs, and melted butter.',
        'Fold the wet mixture into the dry until just combined; a few lumps are fine.',
        'Cook 1/4-cup portions on a buttered griddle over medium heat until bubbles pop, then flip.',
        'Stack, add butter, and drown in maple syrup.',
      ],
    ),
    Recipe(
      id: 'seed-pasta',
      title: 'Lemon Garlic Pasta',
      emoji: '🍝',
      description:
          'A bright weeknight pasta that tastes like it took an hour but uses one pot and one pan.',
      minutes: 30,
      servings: 3,
      ingredients: [
        '12 oz spaghetti',
        '4 cloves garlic, thinly sliced',
        'Zest and juice of 1 lemon',
        '3 tbsp olive oil',
        '2 tbsp butter',
        '1 cup grated parmesan',
        '0.25 cup chopped parsley',
        'Pinch of red pepper flakes',
      ],
      steps: [
        'Boil the spaghetti in well-salted water until al dente; reserve a mug of pasta water.',
        'Meanwhile, warm the oil and butter over low heat and sizzle the garlic until golden.',
        'Add the lemon zest, juice, and pepper flakes, then remove from heat.',
        'Toss the pasta in the pan with a splash of pasta water and the parmesan.',
        'Finish with parsley and an extra grind of black pepper.',
      ],
    ),
    Recipe(
      id: 'seed-sheetpan',
      title: 'Sheet-Pan Chicken',
      emoji: '🍗',
      description:
          'Crispy chicken thighs and potatoes roast together on one pan, so cleanup takes two minutes.',
      minutes: 45,
      servings: 4,
      ingredients: [
        '8 bone-in, skin-on chicken thighs',
        '1 lb baby potatoes, halved',
        '2 tbsp olive oil',
        '1 tsp smoked paprika',
        '1 lemon, cut into wedges',
        '4 cloves garlic, smashed',
        'Salt and black pepper',
      ],
      steps: [
        'Heat the oven to 425°F and toss the potatoes with half the oil, paprika, salt, and pepper.',
        'Season the chicken generously and arrange it skin-side up among the potatoes.',
        'Roast for 35-40 minutes until the skin is crisp and the potatoes are tender.',
        'Scatter the garlic and lemon wedges over the pan for the last 5 minutes.',
        'Rest for 5 minutes, then spoon the pan juices over everything.',
      ],
    ),
    Recipe(
      id: 'seed-avocado',
      title: 'Avocado Toast Deluxe',
      emoji: '🥑',
      description:
          'A five-minute breakfast that earns the word deluxe thanks to a jammy egg on top.',
      minutes: 10,
      servings: 1,
      ingredients: [
        '2 thick slices sourdough bread',
        '1 ripe avocado',
        '1 egg',
        'Juice of 0.5 lemon',
        'Chili flakes',
        'Olive oil, salt, and pepper',
      ],
      steps: [
        'Boil the egg for 7 minutes, then cool it under cold water and peel.',
        'Toast the sourdough until deeply golden and drizzle with olive oil.',
        'Mash the avocado with lemon juice, salt, and pepper, then spread it thickly.',
        'Top with the halved egg, chili flakes, and a final pinch of salt.',
      ],
    ),
    Recipe(
      id: 'seed-yogurt',
      title: 'Berry Yogurt Bowl',
      emoji: '🫐',
      description:
          'A no-cook breakfast bowl that is basically dessert pretending to be responsible.',
      minutes: 5,
      servings: 1,
      ingredients: [
        '1 cup Greek yogurt',
        '0.5 cup mixed berries',
        '0.25 cup granola',
        'Drizzle of honey',
        'A few mint leaves',
      ],
      steps: [
        'Spoon the yogurt into a wide bowl.',
        'Scatter the berries and granola on top.',
        'Finish with honey and mint.',
      ],
    ),
  ];
}
