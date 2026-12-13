import 'package:flutter/material.dart';

void main() {
  runApp(const StressStress069App());
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.emoji,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final int minutes;
  final int servings;
  final String emoji;
  final List<String> ingredients;
  final List<String> steps;
}

class RecipeStore extends ChangeNotifier {
  final List<Recipe> _recipes = _seedRecipes;
  final Set<String> _favoriteIds = {'r2'};

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  static const List<Recipe> _seedRecipes = [
    Recipe(
      id: 'r1',
      title: 'Creamy Garlic Pasta',
      category: 'Dinner',
      description: 'A silky garlic cream sauce tossed with al dente spaghetti.',
      minutes: 30,
      servings: 2,
      emoji: '🍝',
      ingredients: [
        '200 g spaghetti',
        '4 cloves garlic, minced',
        '200 ml heavy cream',
        '40 g grated parmesan',
        '2 tbsp olive oil',
        'Salt and black pepper',
      ],
      steps: [
        'Boil the spaghetti in salted water until al dente.',
        'Warm the olive oil and cook the garlic until fragrant.',
        'Pour in the cream and simmer until slightly thickened.',
        'Stir in the parmesan, then toss with the pasta.',
        'Season with salt and pepper and serve warm.',
      ],
    ),
    Recipe(
      id: 'r2',
      title: 'Avocado Toast Deluxe',
      category: 'Breakfast',
      description: 'Crunchy sourdough topped with smashed avocado and eggs.',
      minutes: 15,
      servings: 1,
      emoji: '🥑',
      ingredients: [
        '2 slices sourdough bread',
        '1 ripe avocado',
        '2 eggs',
        'Chili flakes',
        'Lemon juice, salt, pepper',
      ],
      steps: [
        'Toast the sourdough until golden.',
        'Mash the avocado with lemon juice, salt, and pepper.',
        'Fry or poach the eggs to your liking.',
        'Spread the avocado on the toast and top with the eggs.',
        'Finish with chili flakes and serve immediately.',
      ],
    ),
    Recipe(
      id: 'r3',
      title: 'Berry Yogurt Bowl',
      category: 'Snack',
      description: 'A quick, refreshing bowl of yogurt, berries, and granola.',
      minutes: 5,
      servings: 1,
      emoji: '🫐',
      ingredients: [
        '250 g Greek yogurt',
        '100 g mixed berries',
        '40 g granola',
        '1 tsp honey',
      ],
      steps: [
        'Spoon the yogurt into a bowl.',
        'Rinse the berries and pile them on top.',
        'Add the granola and drizzle with honey.',
      ],
    ),
    Recipe(
      id: 'r4',
      title: 'One-Pot Chili Sin Carne',
      category: 'Dinner',
      description: 'Hearty bean chili with smoky spices, all in one pot.',
      minutes: 40,
      servings: 4,
      emoji: '🌶️',
      ingredients: [
        '2 cans kidney beans',
        '1 can crushed tomatoes',
        '1 onion, diced',
        '1 red bell pepper, diced',
        '2 tsp smoked paprika',
        '1 tsp cumin',
        'Olive oil, salt, pepper',
      ],
      steps: [
        'Sauté the onion and bell pepper in olive oil until soft.',
        'Add the spices and toast for one minute.',
        'Stir in the tomatoes and beans, then simmer for 25 minutes.',
        'Season to taste and serve with rice or bread.',
      ],
    ),
    Recipe(
      id: 'r5',
      title: 'Lemon Drizzle Cake',
      category: 'Dessert',
      description: 'A zesty classic sponge soaked in sharp lemon syrup.',
      minutes: 60,
      servings: 8,
      emoji: '🍋',
      ingredients: [
        '225 g self-raising flour',
        '200 g caster sugar',
        '200 g softened butter',
        '4 eggs',
        '2 lemons, zested and juiced',
      ],
      steps: [
        'Beat the butter and sugar until pale and fluffy.',
        'Whisk in the eggs, then fold in the flour and lemon zest.',
        'Bake at 180°C for 45 minutes until golden.',
        'Warm the lemon juice with a little sugar and drizzle over the cake.',
        'Cool in the tin before slicing.',
      ],
    ),
    Recipe(
      id: 'r6',
      title: 'Miso Soup for Two',
      category: 'Lunch',
      description: 'A comforting Japanese broth with tofu and wakame.',
      minutes: 20,
      servings: 2,
      emoji: '🍜',
      ingredients: [
        '750 ml dashi stock',
        '2 tbsp white miso paste',
        '150 g silken tofu, cubed',
        '1 tbsp dried wakame',
        '2 spring onions, sliced',
      ],
      steps: [
        'Soak the wakame in water until rehydrated.',
        'Heat the dashi until steaming but not boiling.',
        'Whisk in the miso paste until dissolved.',
        'Add the tofu and wakame, then warm gently.',
        'Serve topped with spring onions.',
      ],
    ),
  ];
}

class StressStress069App extends StatelessWidget {
  const StressStress069App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress069',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const RecipeListScreen(),
    );
  }
}

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final RecipeStore _store = RecipeStore();
  String _query = '';
  bool _showFavoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final List<Recipe> filtered = _store.recipes.where((Recipe recipe) {
      final bool matchesQuery = recipe.title
          .toLowerCase()
          .contains(_query.trim().toLowerCase());
      final bool matchesFavorite =
          !_showFavoritesOnly || _store.isFavorite(recipe.id);
      return matchesQuery && matchesFavorite;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            tooltip: 'Show favorites only',
            icon: Icon(
              _showFavoritesOnly ? Icons.star : Icons.star_border,
              color: _showFavoritesOnly
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search recipes',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                isDense: true,
              ),
              onChanged: (String value) {
                setState(() {
                  _query = value;
                });
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(showFavoritesOnly: _showFavoritesOnly)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: filtered.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Recipe recipe = filtered[index];
                      return _RecipeCard(
                        recipe: recipe,
                        isFavorite: _store.isFavorite(recipe.id),
                        onToggleFavorite: () =>
                            _store.toggleFavorite(recipe.id),
                        onOpen: () => _openDetail(context, recipe),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            RecipeDetailScreen(recipe: recipe, store: _store),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.showFavoritesOnly});

  final bool showFavoritesOnly;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text('🍽️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            showFavoritesOnly ? 'No favorites yet' : 'No recipes found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            showFavoritesOnly
                ? 'Tap the star on a recipe to save it here.'
                : 'Try a different search term.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onOpen,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onOpen,
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Text(recipe.emoji, style: const TextStyle(fontSize: 22)),
        ),
        title: Text(
          recipe.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text('${recipe.category} · ${recipe.minutes} min'),
        trailing: IconButton(
          tooltip: 'Toggle favorite',
          icon: Icon(
            isFavorite ? Icons.star : Icons.star_border,
            color: isFavorite ? colors.primary : null,
          ),
          onPressed: onToggleFavorite,
        ),
      ),
    );
  }
}

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe, required this.store});

  final Recipe recipe;
  final RecipeStore store;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final Recipe recipe = widget.recipe;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: <Widget>[
          IconButton(
            tooltip: 'Toggle favorite',
            icon: Icon(
              widget.store.isFavorite(recipe.id)
                  ? Icons.star
                  : Icons.star_border,
              color: widget.store.isFavorite(recipe.id)
                  ? colors.primary
                  : null,
            ),
            onPressed: () {
              setState(() {
                widget.store.toggleFavorite(recipe.id);
              });
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Center(
            child: Text(recipe.emoji, style: const TextStyle(fontSize: 72)),
          ),
          const SizedBox(height: 8),
          Text(recipe.description, textAlign: TextAlign.center,
              style: textTheme.bodyLarge),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _InfoChip(
                icon: Icons.schedule,
                label: '${recipe.minutes} min',
              ),
              const SizedBox(width: 8),
              _InfoChip(
                icon: Icons.people_alt,
                label: '${recipe.servings} servings',
              ),
              const SizedBox(width: 8),
              _InfoChip(icon: Icons.category, label: recipe.category),
            ],
          ),
          const SizedBox(height: 24),
          Text('Ingredients', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: <Widget>[
                for (int i = 0; i < recipe.ingredients.length; i++)
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.check_circle_outline,
                        color: colors.primary),
                    title: Text(recipe.ingredients[i]),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Steps', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          for (int i = 0; i < recipe.steps.length; i++)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.secondaryContainer,
                child: Text('${i + 1}'),
              ),
              title: Text(recipe.steps[i]),
            ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 18, color: colors.primary),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
