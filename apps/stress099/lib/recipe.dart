import 'package:flutter/foundation.dart';

/// A single recipe in the box.
class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.description,
    this.ingredients = const [],
    this.steps = const [],
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  bool isFavorite;
}

/// In-memory state for the recipe box.
class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? seedRecipes}) : _recipes = List.of(seedRecipes ?? _seed());

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List.of(_recipes);

  Recipe? recipeById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(String id) {
    final recipe = recipeById(id);
    if (recipe == null) return;
    recipe.isFavorite = !recipe.isFavorite;
    notifyListeners();
  }

  void addRecipe({required String title, required String description}) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;
    _recipes.add(Recipe(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      title: trimmedTitle,
      description: description.trim(),
    ));
    notifyListeners();
  }

  static List<Recipe> _seed() => [
        Recipe(
          id: 'r1',
          title: 'Fluffy Pancakes',
          description: '🥞 Weekend classic — tall, golden stacks with maple syrup.',
          ingredients: [
            '1½ cups all-purpose flour',
            '2 tbsp sugar',
            '2 tsp baking powder',
            '1¼ cups milk',
            '1 large egg',
            '2 tbsp melted butter',
          ],
          steps: [
            'Whisk the dry ingredients together in a large bowl.',
            'Whisk milk, egg, and melted butter in a second bowl.',
            'Combine wet and dry until just mixed; lumps are fine.',
            'Cook ¼-cup portions on a greased griddle, 2–3 minutes per side.',
          ],
        ),
        Recipe(
          id: 'r2',
          title: 'Garlic Butter Pasta',
          description: '🍝 Ten-minute weeknight dinner with parmesan and parsley.',
          ingredients: [
            '200 g spaghetti',
            '3 tbsp butter',
            '3 cloves garlic, minced',
            '¼ cup grated parmesan',
            'Handful of chopped parsley',
          ],
          steps: [
            'Boil the spaghetti in salted water until al dente.',
            'Melt butter over low heat and cook the garlic until fragrant.',
            'Toss pasta with the garlic butter, adding pasta water to loosen.',
            'Finish with parmesan and parsley.',
          ],
        ),
        Recipe(
          id: 'r3',
          title: 'Margherita Pizza',
          description: '🍕 Crispy homemade crust with tomato, mozzarella, and basil.',
          ingredients: [
            '1 pizza dough ball',
            '½ cup tomato sauce',
            '150 g fresh mozzarella',
            'Fresh basil leaves',
            'Olive oil and flaky salt',
          ],
          steps: [
            'Heat the oven (and a pizza steel if you have one) to 250 °C.',
            'Stretch the dough, then spread on the tomato sauce.',
            'Tear mozzarella over the top and drizzle with olive oil.',
            'Bake 8–10 minutes until blistered, then scatter basil over.',
          ],
        ),
        Recipe(
          id: 'r4',
          title: 'Berry Yogurt Parfait',
          description: '🍓 No-cook breakfast layers of yogurt, granola, and berries.',
          ingredients: [
            '1 cup Greek yogurt',
            '½ cup granola',
            '1 cup mixed berries',
            'A drizzle of honey',
          ],
          steps: [
            'Spoon half the yogurt into a glass.',
            'Layer granola, then berries, then the rest of the yogurt.',
            'Top with more berries and a drizzle of honey.',
          ],
        ),
        Recipe(
          id: 'r5',
          title: 'Avocado Toast',
          description: '🥑 Crunchy sourdough, lemony avocado, and chili flakes.',
          ingredients: [
            '2 slices sourdough bread',
            '1 ripe avocado',
            'Juice of ½ lemon',
            'Chili flakes and salt to taste',
          ],
          steps: [
            'Toast the bread until deeply golden.',
            'Mash the avocado with lemon juice and salt.',
            'Spread on the toast and finish with chili flakes.',
          ],
        ),
      ];
}
