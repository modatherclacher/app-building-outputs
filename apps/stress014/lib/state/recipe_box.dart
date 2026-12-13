import 'package:flutter/widgets.dart';

import '../models/recipe.dart';

/// In-memory store for all recipes plus their favorite flags.
class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe> seed = const []}) : _recipes = List.of(seed);

  final List<Recipe> _recipes;
  final Set<String> _favorites = <String>{};

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  List<Recipe> get favorites =>
      List.unmodifiable(_recipes.where((r) => _favorites.contains(r.id)));

  bool isFavorite(String id) => _favorites.contains(id);

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    _favorites.remove(id);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (!_favorites.add(id)) {
      _favorites.remove(id);
    }
    notifyListeners();
  }
}

/// Exposes the [RecipeBox] to every route, including sheets and dialogs
/// pushed on the root navigator (they sit above the home widget).
class RecipeBoxScope extends InheritedNotifier<RecipeBox> {
  const RecipeBoxScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static RecipeBox of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<RecipeBoxScope>();
    assert(scope != null, 'No RecipeBoxScope found in the widget tree');
    return scope!.notifier!;
  }
}

const List<Recipe> seedRecipes = [
  Recipe(
    id: 'pancakes',
    title: 'Classic Pancakes',
    category: 'Breakfast',
    emoji: '🥞',
    minutes: 20,
    ingredients: [
      '1½ cups all-purpose flour',
      '2 tbsp sugar',
      '2 tsp baking powder',
      '1 cup milk',
      '2 eggs',
      '2 tbsp melted butter',
    ],
    steps: [
      'Whisk the flour, sugar, and baking powder in a large bowl.',
      'In another bowl, beat the eggs with the milk and melted butter.',
      'Fold the wet mixture into the dry ingredients until just combined.',
      'Cook ¼-cup portions on a buttered pan over medium heat until bubbly.',
      'Flip once and cook until golden. Serve warm with syrup.',
    ],
  ),
  Recipe(
    id: 'aglio-olio',
    title: 'Spaghetti Aglio e Olio',
    category: 'Dinner',
    emoji: '🍝',
    minutes: 25,
    ingredients: [
      '12 oz spaghetti',
      '6 cloves garlic, thinly sliced',
      '½ cup olive oil',
      '1 tsp red pepper flakes',
      'Fresh parsley, chopped',
      'Grated parmesan',
    ],
    steps: [
      'Boil the spaghetti in salted water until al dente.',
      'Warm the olive oil with the garlic and pepper flakes over low heat.',
      'Toss the drained pasta in the oil with a splash of pasta water.',
      'Finish with parsley and parmesan. Serve immediately.',
    ],
  ),
  Recipe(
    id: 'chickpea-salad',
    title: 'Mediterranean Chickpea Salad',
    category: 'Lunch',
    emoji: '🥗',
    minutes: 15,
    ingredients: [
      '2 cans chickpeas, drained',
      '1 cucumber, diced',
      'Cherry tomatoes, halved',
      '½ red onion, thinly sliced',
      'Feta cheese, crumbled',
      'Olive oil and lemon juice',
    ],
    steps: [
      'Rinse and drain the chickpeas well.',
      'Toss everything together in a large bowl.',
      'Dress with olive oil, lemon juice, salt, and pepper.',
      'Chill for 10 minutes before serving.',
    ],
  ),
  Recipe(
    id: 'brownies',
    title: 'Fudgy Brownies',
    category: 'Dessert',
    emoji: '🍫',
    minutes: 45,
    ingredients: [
      '½ cup butter',
      '1 cup sugar',
      '2 eggs',
      '⅓ cup cocoa powder',
      '½ cup flour',
      '1 tsp vanilla extract',
    ],
    steps: [
      'Melt the butter and whisk in the sugar and cocoa.',
      'Beat in the eggs one at a time, then add the vanilla.',
      'Fold in the flour until just combined.',
      'Bake in a lined 8×8 pan at 350°F for 25-30 minutes.',
      'Cool completely before slicing into squares.',
    ],
  ),
];
