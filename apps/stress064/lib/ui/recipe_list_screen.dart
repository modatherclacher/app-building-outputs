import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_store.dart';
import 'add_recipe_sheet.dart';
import 'recipe_detail_screen.dart';

/// The recipe box: a scrollable list with an All/Favorites filter and a
/// bottom sheet for adding new recipes.
class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  bool _favoritesOnly = false;

  void _openDetail(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          store: widget.store,
          recipeId: recipe.id,
        ),
      ),
    );
  }

  Future<void> _showAddSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddRecipeSheet(store: widget.store),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final total = store.recipes.length;
        final visible = _favoritesOnly ? store.favorites : store.recipes;
        return Scaffold(
          appBar: AppBar(title: const Text('Recipe Box')),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.restaurant_menu),
                      label: Text('All'),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.star),
                      label: Text('Favorites'),
                    ),
                  ],
                  selected: {_favoritesOnly},
                  onSelectionChanged: (selection) =>
                      setState(() => _favoritesOnly = selection.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    total == 0
                        ? 'Your recipe box is empty'
                        : '${visible.length} of $total recipes',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? _EmptyState(favoritesOnly: _favoritesOnly)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final recipe = visible[index];
                          return _RecipeCard(
                            recipe: recipe,
                            onOpen: () => _openDetail(recipe),
                            onToggleFavorite: () =>
                                store.toggleFavorite(recipe.id),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add recipe'),
          ),
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  final Recipe recipe;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Text(
          recipe.emoji,
          style: const TextStyle(fontSize: 30),
        ),
        title: Text(
          recipe.title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${recipe.minutes} min · ${recipe.ingredients.length} ingredients',
        ),
        trailing: IconButton(
          tooltip:
              recipe.isFavorite ? 'Remove from favorites' : 'Add to favorites',
          icon: Icon(
            recipe.isFavorite
                ? Icons.star_rounded
                : Icons.star_border_rounded,
          ),
          color: recipe.isFavorite
              ? Theme.of(context).colorScheme.primary
              : null,
          onPressed: onToggleFavorite,
        ),
        onTap: onOpen,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.favoritesOnly});

  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            favoritesOnly ? Icons.star_border : Icons.menu_book,
            size: 72,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            favoritesOnly ? 'No favorites yet' : 'No recipes yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            favoritesOnly
                ? 'Tap the star on a recipe to pin it here.'
                : 'Tap “Add recipe” to capture your first dish.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ],
      ),
    );
  }
}
