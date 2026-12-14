import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import '../widgets/recipe_card.dart';
import 'add_recipe_screen.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            RecipeDetailScreen(box: widget.box, recipeId: recipe.id),
      ),
    );
  }

  void _openAdd() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => AddRecipeScreen(box: widget.box),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final RecipeBox box = widget.box;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: box,
      builder: (BuildContext context, Widget? child) {
        final List<Recipe> recipes = _favoritesOnly
            ? box.visibleRecipes
                .where((Recipe recipe) => recipe.favorite)
                .toList(growable: false)
            : box.visibleRecipes;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 70,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Recipe Box'),
                Text(
                  '${box.all.length} recipes · ${box.favoriteCount} saved',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton.filledTonal(
                  onPressed: () {
                    setState(() => _favoritesOnly = !_favoritesOnly);
                  },
                  tooltip: _favoritesOnly
                      ? 'Show all recipes'
                      : 'Show favourites only',
                  icon: Icon(
                    _favoritesOnly
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New recipe'),
          ),
          body: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: box.setQuery,
                    decoration: InputDecoration(
                      hintText: 'Search recipes or ingredients',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: box.query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                box.setQuery('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: box.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (BuildContext context, int index) {
                        final String category = box.categories[index];
                        final bool selected = category == box.category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) => box.setCategory(category),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: recipes.isEmpty
                        ? _EmptyState(favoritesOnly: _favoritesOnly)
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 110),
                            itemCount: recipes.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (BuildContext context, int index) {
                              final Recipe recipe = recipes[index];
                              return RecipeCard(
                                recipe: recipe,
                                onTap: () => _openDetail(recipe),
                                onFavorite: () =>
                                    box.toggleFavorite(recipe.id),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.favoritesOnly});

  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              favoritesOnly ? '💛' : '🍽️',
              style: const TextStyle(fontSize: 54),
            ),
            const SizedBox(height: 16),
            Text(
              favoritesOnly ? 'No favourites yet' : 'No recipes found',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              favoritesOnly
                  ? 'Tap the heart on a recipe to keep it close at hand.'
                  : 'Try a different search term or category.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
