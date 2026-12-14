import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox.seeded({List<Recipe>? recipes}) {
    _recipes.addAll(recipes ?? _defaultRecipes());
  }

  final List<Recipe> _recipes = <Recipe>[];
  String _query = '';
  String _category = 'All';

  String get query => _query;
  String get category => _category;

  List<Recipe> get all => List<Recipe>.unmodifiable(_recipes);

  int get favoriteCount => _recipes.where((Recipe r) => r.favorite).length;

  List<String> get categories {
    final Set<String> seen = <String>{'All'};
    for (final Recipe recipe in _recipes) {
      seen.add(recipe.category);
    }
    return seen.toList(growable: false);
  }

  List<Recipe> get visibleRecipes {
    final String needle = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      final bool matchesCategory =
          _category == 'All' || recipe.category == _category;
      if (!matchesCategory) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(needle) ||
          recipe.description.toLowerCase().contains(needle) ||
          recipe.category.toLowerCase().contains(needle) ||
          recipe.ingredients.any(
            (String item) => item.toLowerCase().contains(needle),
          );
    }).toList(growable: false);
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

  void toggleFavorite(String id) {
    for (final Recipe recipe in _recipes) {
      if (recipe.id == id) {
        recipe.favorite = !recipe.favorite;
        notifyListeners();
        return;
      }
    }
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    _query = '';
    _category = 'All';
    notifyListeners();
  }

  static List<Recipe> _defaultRecipes() {
    return <Recipe>[
      Recipe(
        id: 'tomato-pasta',
        title: 'Creamy Tomato Pasta',
        description:
            'Silky rigatoni in a garlicky tomato cream sauce, finished with '
            'parmesan and torn basil.',
        emoji: '🍝',
        category: 'Italian',
        minutes: 30,
        servings: 4,
        ingredients: <String>[
          '400 g rigatoni',
          '2 tbsp olive oil',
          '1 small onion, finely chopped',
          '3 garlic cloves, minced',
          '800 g crushed tomatoes',
          '120 ml double cream',
          '60 g parmesan, grated',
          'A handful of fresh basil',
          'Salt and black pepper',
        ],
        steps: <String>[
          'Cook the rigatoni in salted water until just al dente.',
          'Warm the olive oil and soften the onion for 4 minutes.',
          'Add the garlic and cook until fragrant, about 30 seconds.',
          'Stir in the tomatoes and simmer for 10 minutes.',
          'Pour in the cream and parmesan, then season to taste.',
          'Toss the pasta through the sauce and finish with basil.',
        ],
        favorite: true,
      ),
      Recipe(
        id: 'avocado-toast',
        title: 'Smashed Avocado Toast',
        description:
            'Toasted sourdough piled with lime-smashed avocado, chilli flakes '
            'and a jammy egg.',
        emoji: '🥑',
        category: 'Breakfast',
        minutes: 10,
        servings: 2,
        ingredients: <String>[
          '2 thick slices sourdough',
          '1 ripe avocado',
          'Juice of half a lime',
          '2 eggs',
          'Chilli flakes',
          'Flaky salt and pepper',
        ],
        steps: <String>[
          'Toast the sourdough until golden and crisp.',
          'Mash the avocado with lime juice, salt and pepper.',
          'Soft-boil the eggs for 6 minutes, then peel.',
          'Spread the avocado on the toast and top with the eggs.',
          'Finish with chilli flakes and a pinch of flaky salt.',
        ],
      ),
      Recipe(
        id: 'tikka-masala',
        title: 'Chicken Tikka Masala',
        description:
            'Charred yoghurt-marinated chicken folded into a warming, '
            'tomato-rich spice sauce.',
        emoji: '🍛',
        category: 'Indian',
        minutes: 45,
        servings: 4,
        ingredients: <String>[
          '600 g chicken thighs, cubed',
          '150 g yoghurt',
          '1 tbsp garam masala',
          '1 tbsp smoked paprika',
          '2 tbsp ghee or oil',
          '1 onion, finely diced',
          '3 garlic cloves, minced',
          '1 tbsp ginger, grated',
          '400 g tomato passata',
          '100 ml double cream',
          'Fresh coriander',
        ],
        steps: <String>[
          'Marinate the chicken in yoghurt, garam masala and paprika.',
          'Sear the chicken in a hot pan until charred, then set aside.',
          'Soften the onion in ghee, then add garlic and ginger.',
          'Pour in the passata and simmer for 15 minutes.',
          'Return the chicken, stir in the cream and warm through.',
          'Scatter with coriander and serve with rice.',
        ],
      ),
      Recipe(
        id: 'blueberry-muffins',
        title: 'Lemon Blueberry Muffins',
        description:
            'Fluffy bakery-style muffins with juicy blueberries and a bright '
            'hit of lemon zest.',
        emoji: '🧁',
        category: 'Baking',
        minutes: 35,
        servings: 12,
        ingredients: <String>[
          '250 g plain flour',
          '2 tsp baking powder',
          '120 g caster sugar',
          '2 eggs',
          '180 ml milk',
          '100 g melted butter',
          'Zest of 1 lemon',
          '200 g blueberries',
        ],
        steps: <String>[
          'Heat the oven to 200°C and line a muffin tin.',
          'Whisk the flour, baking powder and sugar together.',
          'Beat the eggs, milk, butter and lemon zest in a jug.',
          'Fold the wet mix into the dry, then stir in the blueberries.',
          'Divide between the cases and bake for 20 minutes.',
        ],
      ),
      Recipe(
        id: 'buddha-bowl',
        title: 'Rainbow Buddha Bowl',
        description:
            'Roasted vegetables, crispy chickpeas and quinoa with a creamy '
            'tahini dressing.',
        emoji: '🥗',
        category: 'Vegan',
        minutes: 25,
        servings: 2,
        ingredients: <String>[
          '150 g quinoa',
          '1 sweet potato, cubed',
          '1 red pepper, sliced',
          '400 g chickpeas, drained',
          '2 tbsp olive oil',
          '2 tbsp tahini',
          'Juice of 1 lemon',
          '1 avocado, sliced',
          'Baby spinach',
        ],
        steps: <String>[
          'Heat the oven to 220°C and cook the quinoa.',
          'Toss the sweet potato and pepper with oil and roast for 15 minutes.',
          'Add the chickpeas and roast for a further 10 minutes.',
          'Whisk the tahini with lemon juice and a splash of water.',
          'Build bowls with quinoa, spinach, vegetables and avocado.',
          'Drizzle generously with the tahini dressing.',
        ],
      ),
      Recipe(
        id: 'miso-ramen',
        title: 'Weeknight Miso Ramen',
        description:
            'A quick, deeply savoury broth with noodles, corn, greens and a '
            'soft-boiled egg.',
        emoji: '🍜',
        category: 'Japanese',
        minutes: 40,
        servings: 2,
        ingredients: <String>[
          '2 portions ramen noodles',
          '1 litre vegetable stock',
          '2 tbsp white miso paste',
          '1 tbsp soy sauce',
          '1 tsp sesame oil',
          '2 eggs',
          '100 g sweetcorn',
          '2 spring onions, sliced',
          'Handful of pak choi',
        ],
        steps: <String>[
          'Soft-boil the eggs for 6 minutes, then cool and peel.',
          'Warm the stock and whisk in the miso and soy sauce.',
          'Add the pak choi and corn and simmer for 3 minutes.',
          'Cook the noodles separately, then divide between bowls.',
          'Ladle over the broth and top with eggs, spring onion and sesame oil.',
        ],
        favorite: true,
      ),
    ];
  }
}
