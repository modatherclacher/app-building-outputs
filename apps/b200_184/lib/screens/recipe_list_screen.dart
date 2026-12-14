import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            RecipeDetailScreen(box: widget.box, recipeId: recipe.id),
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();
    widget.box.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.box;

    return ListenableBuilder(
      listenable: box,
      builder: (context, child) {
        final recipes = box.visibleRecipes;
        final hasFilters =
            box.query.isNotEmpty ||
            box.category != 'All' ||
            box.showFavoritesOnly;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: <Widget>[
              IconButton(
                tooltip: box.showFavoritesOnly
                    ? 'Show all recipes'
                    : 'Show saved recipes',
                isSelected: box.showFavoritesOnly,
                onPressed: box.toggleFavoritesOnly,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: const Icon(Icons.favorite),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: box.setQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search recipes or ingredients',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: box.query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                box.setQuery('');
                              },
                              icon: const Icon(Icons.close),
                            ),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: box.categories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = box.categories[index];
                      return ChoiceChip(
                        label: Text(category),
                        selected: box.category == category,
                        onSelected: (selected) {
                          box.setCategory(selected ? category : 'All');
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Row(
                    children: <Widget>[
                      Text(
                        '${recipes.length} '
                        '${recipes.length == 1 ? 'recipe' : 'recipes'}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      if (box.favoriteCount > 0)
                        Text(
                          '${box.favoriteCount} saved',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: recipes.isEmpty
                      ? _EmptyState(
                          hasFilters: hasFilters,
                          favoritesOnly: box.showFavoritesOnly,
                          onClear: _clearFilters,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: recipes.length,
                          itemBuilder: (context, index) {
                            final recipe = recipes[index];
                            return RecipeCard(
                              recipe: recipe,
                              isFavorite: box.isFavorite(recipe.id),
                              onTap: () => _openRecipe(recipe),
                              onFavorite: () => box.toggleFavorite(recipe.id),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasFilters,
    required this.favoritesOnly,
    required this.onClear,
  });

  final bool hasFilters;
  final bool favoritesOnly;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = favoritesOnly
        ? 'No saved recipes yet'
        : hasFilters
        ? 'No recipes found'
        : 'Your recipe box is empty';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              favoritesOnly ? '💛' : '🍽️',
              style: const TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              favoritesOnly
                  ? 'Tap the heart on a recipe to keep it here.'
                  : 'Try a different search or category.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...<Widget>[
              const SizedBox(height: 20),
              FilledButton.tonalIcon(
                onPressed: onClear,
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
