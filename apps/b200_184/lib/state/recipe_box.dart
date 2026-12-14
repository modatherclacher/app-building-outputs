import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = List<Recipe>.unmodifiable(_seedRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  String _category = 'All';
  bool _showFavoritesOnly = false;

  List<Recipe> get recipes => _recipes;
  String get query => _query;
  String get category => _category;
  bool get showFavoritesOnly => _showFavoritesOnly;
  int get favoriteCount => _favoriteIds.length;

  List<String> get categories {
    final values = _recipes.map((recipe) => recipe.category).toSet().toList()
      ..sort();
    return <String>['All', ...values];
  }

  List<Recipe> get visibleRecipes {
    final normalizedQuery = _query.trim().toLowerCase();
    return _recipes
        .where((recipe) {
          if (_showFavoritesOnly && !_favoriteIds.contains(recipe.id)) {
            return false;
          }
          if (_category != 'All' && recipe.category != _category) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return recipe.title.toLowerCase().contains(normalizedQuery) ||
              recipe.description.toLowerCase().contains(normalizedQuery) ||
              recipe.ingredients.any(
                (ingredient) =>
                    ingredient.toLowerCase().contains(normalizedQuery),
              );
        })
        .toList(growable: false);
  }

  Recipe recipeById(String id) {
    return _recipes.firstWhere((recipe) => recipe.id == id);
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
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

  void setCategory(String value) {
    if (_category == value) {
      return;
    }
    _category = value;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = 'All';
    _showFavoritesOnly = false;
    notifyListeners();
  }
}

const List<Recipe> _seedRecipes = <Recipe>[
  Recipe(
    id: 'pancakes',
    title: 'Fluffy Pancakes',
    description:
        'Cloud-soft buttermilk pancakes with crisp edges and a maple drizzle.',
    category: 'Breakfast',
    minutes: 20,
    servings: 4,
    emoji: '🥞',
    ingredients: <String>[
      '1 1/2 cups all-purpose flour',
      '2 tablespoons sugar',
      '2 teaspoons baking powder',
      '1/2 teaspoon salt',
      '1 1/4 cups buttermilk',
      '1 large egg',
      '3 tablespoons melted butter',
      'Maple syrup, for serving',
    ],
    steps: <String>[
      'Whisk the flour, sugar, baking powder, and salt in a large bowl.',
      'Beat the buttermilk, egg, and melted butter together in a jug.',
      'Pour the wet ingredients into the dry and stir until just combined; a few lumps are fine.',
      'Rest the batter for 5 minutes while a non-stick pan heats over medium heat.',
      'Cook 1/4 cup scoops for 2-3 minutes per side, until golden and puffed.',
      'Stack the pancakes and finish with a generous drizzle of maple syrup.',
    ],
  ),
  Recipe(
    id: 'buddha-bowl',
    title: 'Rainbow Buddha Bowl',
    description: 'Roasted vegetables, crunchy chickpeas, and a bright lemon-tahini sauce.',
    category: 'Lunch',
    minutes: 25,
    servings: 2,
    emoji: '🥗',
    ingredients: <String>[
      '1 cup cooked quinoa',
      '1 cup roasted sweet potato cubes',
      '1 cup shredded red cabbage',
      '1/2 cup sliced cucumber',
      '1/2 cup canned chickpeas, rinsed',
      '2 tablespoons tahini',
      '1 tablespoon lemon juice',
      '1 teaspoon maple syrup',
      'Toasted sesame seeds',
    ],
    steps: <String>[
      'Divide the quinoa between two wide bowls.',
      'Arrange the sweet potato, cabbage, cucumber, and chickpeas in colorful sections.',
      'Whisk the tahini, lemon juice, maple syrup, and 2 tablespoons of water until pourable.',
      'Spoon the dressing over the bowls and scatter with sesame seeds.',
      'Serve immediately, or pack the dressing separately for lunch.',
    ],
  ),
  Recipe(
    id: 'tomato-pasta',
    title: 'Creamy Tomato Pasta',
    description: 'A weeknight favorite with silky tomato sauce, garlic, and fresh basil.',
    category: 'Dinner',
    minutes: 30,
    servings: 4,
    emoji: '🍝',
    ingredients: <String>[
      '12 ounces rigatoni',
      '2 tablespoons olive oil',
      '3 cloves garlic, thinly sliced',
      '1 can crushed tomatoes',
      '1/2 cup heavy cream',
      '1/3 cup grated Parmesan',
      'A handful of fresh basil',
      'Salt and black pepper',
    ],
    steps: <String>[
      'Boil the pasta in well-salted water until just shy of al dente.',
      'Warm the olive oil in a wide pan and gently cook the garlic until fragrant.',
      'Add the crushed tomatoes and simmer for 10 minutes, stirring occasionally.',
      'Stir in the cream and Parmesan, then season with salt and pepper.',
      'Drain the pasta, reserving a splash of cooking water, and toss it through the sauce.',
      'Loosen with pasta water if needed and finish with torn basil.',
    ],
  ),
  Recipe(
    id: 'lemon-tart',
    title: 'Lemon Berry Tart',
    description:
        'A buttery shortbread crust filled with lemon curd and fresh berries.',
    category: 'Dessert',
    minutes: 45,
    servings: 8,
    emoji: '🍋',
    ingredients: <String>[
      '1 1/2 cups crushed shortbread cookies',
      '6 tablespoons melted butter',
      '1 cup lemon curd',
      '1 cup mixed berries',
      '1/2 cup whipped cream',
      'Zest of 1 lemon',
    ],
    steps: <String>[
      'Heat the oven to 350 F and lightly grease a 9-inch tart pan.',
      'Mix the cookie crumbs and melted butter, then press firmly into the pan.',
      'Bake the crust for 10 minutes and cool completely.',
      'Spread the lemon curd into the cooled crust.',
      'Top with berries, whipped cream, and a little lemon zest just before serving.',
    ],
  ),
  Recipe(
    id: 'chickpea-soup',
    title: 'Smoky Chickpea Soup',
    description:
        'A cozy, pantry-friendly soup with smoked paprika and wilted greens.',
    category: 'Dinner',
    minutes: 35,
    servings: 4,
    emoji: '🍲',
    ingredients: <String>[
      '2 tablespoons olive oil',
      '1 yellow onion, diced',
      '2 carrots, diced',
      '3 cloves garlic, minced',
      '2 teaspoons smoked paprika',
      '2 cans chickpeas, drained',
      '4 cups vegetable stock',
      '2 cups baby spinach',
      'Lemon wedges, for serving',
    ],
    steps: <String>[
      'Heat the olive oil in a soup pot and soften the onion and carrots for 6 minutes.',
      'Add the garlic and smoked paprika and cook for 1 minute more.',
      'Stir in the chickpeas and vegetable stock and bring to a gentle boil.',
      'Simmer for 15 minutes, then mash a few chickpeas to thicken the broth.',
      'Fold in the spinach until wilted and serve with lemon wedges.',
    ],
  ),
  Recipe(
    id: 'avocado-toast',
    title: 'Loaded Avocado Toast',
    description:
        'Sourdough piled with smashed avocado, radish, egg, and chili flakes.',
    category: 'Breakfast',
    minutes: 10,
    servings: 2,
    emoji: '🥑',
    ingredients: <String>[
      '2 thick slices sourdough',
      '1 ripe avocado',
      '1 teaspoon lemon juice',
      '2 radishes, thinly sliced',
      '2 soft-boiled eggs',
      'Pinch of chili flakes',
      'Flaky salt and black pepper',
    ],
    steps: <String>[
      'Toast the sourdough until deeply golden.',
      'Smash the avocado with lemon juice, salt, and pepper.',
      'Spread the avocado over the toast and top with radish slices.',
      'Halve the eggs and place them on top.',
      'Finish with chili flakes and a little flaky salt.',
    ],
  ),
];
