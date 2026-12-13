import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

/// In-memory recipe box: holds the seed recipes, favorite ids and the
/// favorites-only filter. Widgets listen via [ChangeNotifier].
class RecipeBox extends ChangeNotifier {
  RecipeBox()
      : _recipes = [
          const Recipe(
            id: 'pasta',
            title: 'Garlic Butter Pasta',
            emoji: '🍝',
            description:
                'Silky spaghetti tossed in a garlicky butter sauce, finished with parmesan and parsley.',
            minutes: 20,
            servings: 2,
            ingredients: [
              '200 g spaghetti',
              '4 cloves garlic, thinly sliced',
              '60 g butter',
              '1 tbsp olive oil',
              '30 g grated parmesan',
              'Small bunch of parsley, chopped',
            ],
            steps: [
              'Boil the spaghetti in well-salted water until al dente.',
              'Meanwhile, melt the butter with the garlic and olive oil over low heat.',
              'Toss the drained pasta with the sauce and a splash of pasta water.',
              'Off the heat, fold in parmesan and parsley and serve immediately.',
            ],
          ),
          const Recipe(
            id: 'pancakes',
            title: 'Blueberry Pancakes',
            emoji: '🥞',
            description:
                'Fluffy weekend pancakes studded with blueberries, best with maple syrup.',
            minutes: 25,
            servings: 4,
            ingredients: [
              '250 g flour',
              '2 tsp baking powder',
              '2 tbsp sugar',
              '300 ml milk',
              '2 eggs',
              '150 g blueberries',
              'Butter, for the pan',
            ],
            steps: [
              'Whisk the dry ingredients, then whisk in milk and eggs until smooth.',
              'Fold in the blueberries gently so they stay whole.',
              'Cook ladlefuls in a buttered pan until bubbles pop, then flip.',
              'Stack, drizzle with maple syrup and serve warm.',
            ],
          ),
          const Recipe(
            id: 'shakshuka',
            title: 'Shakshuka',
            emoji: '🍳',
            description:
                'Eggs poached in a smoky tomato and pepper sauce, scooped up with bread.',
            minutes: 30,
            servings: 2,
            ingredients: [
              '4 eggs',
              '400 g canned tomatoes',
              '1 red pepper, sliced',
              '1 onion, diced',
              '2 tsp smoked paprika',
              '2 tsp cumin',
              'Feta and bread, to serve',
            ],
            steps: [
              'Soften the onion and pepper in olive oil until sweet.',
              'Add the spices, then the tomatoes, and simmer for 10 minutes.',
              'Make wells in the sauce and crack in the eggs; cover and cook until set.',
              'Crumble feta on top and serve with plenty of bread.',
            ],
          ),
          const Recipe(
            id: 'flatbread',
            title: 'Margherita Flatbread',
            emoji: '🍕',
            description:
                'Crisp flatbread with tomato, mozzarella and basil — a 15-minute pizza night.',
            minutes: 15,
            servings: 2,
            ingredients: [
              '2 flatbreads',
              '150 g passata',
              '125 g mozzarella, torn',
              'Fresh basil leaves',
              'Olive oil and salt',
            ],
            steps: [
              'Heat the oven to 220°C with a tray inside.',
              'Spread passata over the flatbreads and scatter on the mozzarella.',
              'Bake directly on the hot tray until the cheese bubbles.',
              'Finish with basil, a thread of olive oil and flaky salt.',
            ],
          ),
          const Recipe(
            id: 'miso-soup',
            title: 'Quick Miso Soup',
            emoji: '🍜',
            description:
                'A five-minute restorative broth with tofu, wakame and scallions.',
            minutes: 10,
            servings: 2,
            ingredients: [
              '700 ml dashi or light stock',
              '2 tbsp miso paste',
              '150 g silken tofu, cubed',
              '1 tsp dried wakame',
              '2 scallions, sliced',
            ],
            steps: [
              'Soak the wakame in water for 5 minutes; cube the tofu.',
              'Warm the dashi and add the tofu and wakame.',
              'Take off the heat, then whisk in the miso until dissolved.',
              'Top with scallions and serve warm.',
            ],
          ),
        ];

  final List<Recipe> _recipes;
  final Set<String> _favorites = {'pasta', 'shakshuka'};
  bool _showFavoritesOnly = false;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<Recipe> get visibleRecipes => _showFavoritesOnly
      ? _recipes.where((r) => _favorites.contains(r.id)).toList()
      : List<Recipe>.unmodifiable(_recipes);

  bool get showFavoritesOnly => _showFavoritesOnly;

  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (!_favorites.remove(id)) _favorites.add(id);
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }
}
