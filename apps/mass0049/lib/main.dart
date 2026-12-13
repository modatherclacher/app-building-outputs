import 'package:flutter/material.dart';

void main() {
  runApp(const MassApp());
}

class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) => Recipe(
        id: id,
        title: title,
        emoji: emoji,
        category: category,
        minutes: minutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}

class RecipeStore extends ChangeNotifier {
  RecipeStore() {
    _recipes.addAll([
      Recipe(
        id: 'r1',
        title: 'Honey Garlic Salmon',
        emoji: '🐟',
        category: 'Dinner',
        minutes: 25,
        servings: 2,
        ingredients: [
          '2 salmon fillets',
          '3 tbsp honey',
          '4 cloves garlic, minced',
          '2 tbsp soy sauce',
          '1 tbsp olive oil',
          'Lemon wedges, to serve',
        ],
        steps: [
          'Pat the salmon dry and season with salt and pepper.',
          'Whisk honey, soy sauce and garlic in a small bowl.',
          'Sear salmon skin-side up in olive oil for 4 minutes.',
          'Flip, add the glaze and cook 4 more minutes, spooning it over.',
          'Rest 2 minutes and serve with lemon wedges.',
        ],
      ),
      Recipe(
        id: 'r2',
        title: 'Creamy Mushroom Pasta',
        emoji: '🍝',
        category: 'Dinner',
        minutes: 30,
        servings: 3,
        ingredients: [
          '300 g tagliatelle',
          '400 g mixed mushrooms, sliced',
          '2 shallots, diced',
          '200 ml double cream',
          '50 g parmesan, grated',
          'Handful of parsley, chopped',
        ],
        steps: [
          'Cook the pasta in salted water until al dente.',
          'Sauté shallots, then mushrooms, until golden.',
          'Add cream and simmer for 3 minutes.',
          'Toss with pasta, parmesan and parsley.',
        ],
      ),
      Recipe(
        id: 'r3',
        title: 'Shakshuka',
        emoji: '🍳',
        category: 'Breakfast',
        minutes: 35,
        servings: 4,
        ingredients: [
          '6 eggs',
          '1 can chopped tomatoes',
          '1 red pepper, sliced',
          '1 onion, diced',
          '2 tsp smoked paprika',
          '1 tsp cumin',
          'Feta and coriander, to finish',
        ],
        steps: [
          'Soften the onion and pepper in olive oil.',
          'Add spices, then tomatoes; simmer 10 minutes.',
          'Make wells and crack in the eggs; cover and cook 8 minutes.',
          'Crumble over feta and coriander; serve with bread.',
        ],
      ),
      Recipe(
        id: 'r4',
        title: 'Berry Yogurt Bowl',
        emoji: '🫐',
        category: 'Breakfast',
        minutes: 5,
        servings: 1,
        ingredients: [
          '200 g Greek yogurt',
          '100 g mixed berries',
          '2 tbsp granola',
          '1 tsp honey',
        ],
        steps: [
          'Spoon yogurt into a bowl.',
          'Top with berries and granola.',
          'Drizzle with honey and serve.',
        ],
      ),
    ]);
  }

  final List<Recipe> _recipes = [];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  List<Recipe> get favorites =>
      _recipes.where((r) => r.isFavorite).toList(growable: false);

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }
}

class MassApp extends StatelessWidget {
  const MassApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = RecipeStore();
    return MaterialApp(
      title: 'Mass',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(store: store),
    );
  }
}

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  bool _showFavoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final recipes =
        _showFavoritesOnly ? widget.store.favorites : widget.store.recipes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mass'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  selected: !_showFavoritesOnly,
                  label: const Text('All recipes'),
                  onSelected: (_) => setState(() => _showFavoritesOnly = false),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  selected: _showFavoritesOnly,
                  label: const Text('Favorites'),
                  onSelected: (_) => setState(() => _showFavoritesOnly = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: recipes.isEmpty
                ? _EmptyState(showFavoritesOnly: _showFavoritesOnly)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Hero(
                            tag: recipe.id,
                            child: CircleAvatar(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                              child: Text(
                                recipe.emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                          title: Text(
                            recipe.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            '${recipe.category} · ${recipe.minutes} min · ${recipe.servings} servings',
                          ),
                          trailing: Icon(
                            recipe.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: recipe.isFavorite ? Colors.red : null,
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RecipeDetailScreen(
                                store: widget.store,
                                recipeId: recipe.id,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            showFavoritesOnly ? Icons.favorite_border : Icons.restaurant_menu,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            showFavoritesOnly
                ? 'No favorites yet — tap the heart on a recipe.'
                : 'No recipes in the box yet.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.store,
    required this.recipeId,
  });

  final RecipeStore store;
  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<String> _checkedIngredients = <String>{};

  @override
  Widget build(BuildContext context) {
    final recipe = widget.store.byId(widget.recipeId);
    if (recipe == null) {
      return const Scaffold(body: Center(child: Text('Recipe not found.')));
    }
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            tooltip: 'Toggle favorite',
            icon: Icon(
              recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
            ),
            onPressed: () => widget.store.toggleFavorite(recipe.id),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final current = widget.store.byId(widget.recipeId);
          if (current == null) {
            return const Center(child: Text('Recipe not found.'));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Hero(
                tag: current.id,
                child: Container(
                  height: 160,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    current.emoji,
                    style: const TextStyle(fontSize: 72),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  current.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.schedule, size: 18, color: colorScheme.primary),
                  Text(' ${current.minutes} min'),
                  const SizedBox(width: 16),
                  Icon(Icons.group, size: 18, color: colorScheme.primary),
                  Text(' ${current.servings} servings'),
                  const SizedBox(width: 16),
                  Icon(Icons.category, size: 18, color: colorScheme.primary),
                  Text(' ${current.category}'),
                ],
              ),
              const SizedBox(height: 24),
              Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final ingredient in current.ingredients)
                      CheckboxListTile(
                        value: _checkedIngredients.contains(ingredient),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          ingredient,
                          style: _checkedIngredients.contains(ingredient)
                              ? TextStyle(
                                  color: colorScheme.outline,
                                  decoration: TextDecoration.lineThrough,
                                )
                              : null,
                        ),
                        onChanged: (_) => setState(() {
                          if (!_checkedIngredients.add(ingredient)) {
                            _checkedIngredients.remove(ingredient);
                          }
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Steps', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (var i = 0; i < current.steps.length; i++)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text('${i + 1}'),
                    ),
                    title: Text(current.steps[i]),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
