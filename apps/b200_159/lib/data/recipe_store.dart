import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  final List<Recipe> _recipes = const [
    Recipe(
      id: 'pasta',
      title: 'Creamy Tomato Pasta',
      emoji: '🍝',
      category: 'Dinner',
      minutes: 25,
      servings: 4,
      ingredients: [
        '350 g spaghetti',
        '2 tbsp olive oil',
        '1 onion, finely chopped',
        '2 garlic cloves, minced',
        '400 g crushed tomatoes',
        '120 ml heavy cream',
        '1 tsp dried oregano',
        'Salt and black pepper',
        'Fresh basil to serve',
      ],
      steps: [
        'Cook the spaghetti in salted boiling water until al dente.',
        'Warm the olive oil and soften the onion for 4 minutes.',
        'Add the garlic and cook for 30 seconds until fragrant.',
        'Stir in the tomatoes, oregano, salt and pepper; simmer 10 minutes.',
        'Pour in the cream and simmer for 3 more minutes.',
        'Toss with the pasta and finish with fresh basil.',
      ],
    ),
    Recipe(
      id: 'pancakes',
      title: 'Fluffy Buttermilk Pancakes',
      emoji: '🥞',
      category: 'Breakfast',
      minutes: 20,
      servings: 3,
      ingredients: [
        '200 g all-purpose flour',
        '2 tbsp sugar',
        '2 tsp baking powder',
        '1/2 tsp baking soda',
        '1/4 tsp salt',
        '300 ml buttermilk',
        '1 egg',
        '2 tbsp melted butter',
        'Maple syrup to serve',
      ],
      steps: [
        'Whisk the flour, sugar, baking powder, baking soda and salt.',
        'Beat the buttermilk, egg and melted butter in another bowl.',
        'Fold the wet mixture into the dry ingredients until just combined.',
        'Rest the batter for 5 minutes while the pan heats.',
        'Cook pancakes for 2 minutes per side until golden.',
        'Stack and serve with maple syrup.',
      ],
    ),
    Recipe(
      id: 'salad',
      title: 'Avocado Chickpea Salad',
      emoji: '🥗',
      category: 'Lunch',
      minutes: 12,
      servings: 2,
      ingredients: [
        '1 ripe avocado, diced',
        '400 g chickpeas, drained',
        '1 cup cherry tomatoes, halved',
        '1/2 red onion, thinly sliced',
        '1 tbsp lemon juice',
        '2 tbsp olive oil',
        'Handful of parsley',
        'Salt and chili flakes',
      ],
      steps: [
        'Rinse and drain the chickpeas well.',
        'Combine the chickpeas, tomatoes and red onion in a bowl.',
        'Gently fold in the avocado so it stays chunky.',
        'Whisk the lemon juice, olive oil, salt and chili flakes.',
        'Pour the dressing over the salad and toss with parsley.',
      ],
    ),
    Recipe(
      id: 'cookies',
      title: 'Brown Butter Chocolate Cookies',
      emoji: '🍪',
      category: 'Dessert',
      minutes: 35,
      servings: 12,
      ingredients: [
        '115 g butter',
        '100 g brown sugar',
        '50 g white sugar',
        '1 egg',
        '1 tsp vanilla extract',
        '150 g flour',
        '1/2 tsp baking soda',
        '1/4 tsp salt',
        '150 g dark chocolate chunks',
      ],
      steps: [
        'Melt the butter in a pan until it smells nutty; cool slightly.',
        'Whisk the brown butter with both sugars until glossy.',
        'Beat in the egg and vanilla.',
        'Fold in the flour, baking soda and salt.',
        'Add the chocolate chunks and chill the dough for 15 minutes.',
        'Bake at 180°C for 10–12 minutes until the edges are set.',
      ],
    ),
    Recipe(
      id: 'ramen',
      title: 'Quick Miso Ramen',
      emoji: '🍜',
      category: 'Dinner',
      minutes: 18,
      servings: 2,
      ingredients: [
        '2 portions fresh ramen noodles',
        '1 tbsp sesame oil',
        '2 tbsp white miso paste',
        '700 ml vegetable stock',
        '1 tbsp soy sauce',
        '2 soft-boiled eggs',
        '1 cup baby spinach',
        '2 spring onions, sliced',
      ],
      steps: [
        'Warm the sesame oil and whisk in the miso paste.',
        'Add the stock and soy sauce and bring to a gentle simmer.',
        'Cook the noodles in the broth for 3 minutes.',
        'Stir in the spinach until wilted.',
        'Divide into bowls and top with halved eggs and spring onions.',
      ],
    ),
    Recipe(
      id: 'toast',
      title: 'Whipped Feta Toast',
      emoji: '🍞',
      category: 'Snack',
      minutes: 8,
      servings: 2,
      ingredients: [
        '2 thick slices sourdough',
        '150 g feta',
        '2 tbsp Greek yogurt',
        '1 tbsp olive oil',
        '1 tsp honey',
        '1/2 tsp chili flakes',
        'A few mint leaves',
      ],
      steps: [
        'Toast the sourdough until crisp and golden.',
        'Blend the feta, yogurt and olive oil until smooth.',
        'Spread the whipped feta generously over the toast.',
        'Drizzle with honey and scatter chili flakes and mint.',
      ],
    ),
  ];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  List<String> get categories {
    final seen = <String>{};
    for (final recipe in _recipes) {
      seen.add(recipe.category);
    }
    return seen.toList()..sort();
  }

  Recipe byId(String id) {
    return _recipes.firstWhere((recipe) => recipe.id == id);
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(
      favorite: !_recipes[index].favorite,
    );
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
