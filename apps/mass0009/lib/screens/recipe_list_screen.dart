import 'package:flutter/material.dart';

import '../state/recipe_box_scope.dart';
import 'recipe_detail_screen.dart';
import 'recipe_edit_screen.dart';

/// Home screen: the recipe list with a favorites filter and an
/// entry point for adding new recipes.
class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final box = RecipeBoxScope.of(context);
    final allRecipes = box.recipes;
    final visible = _favoritesOnly
        ? allRecipes.where((recipe) => recipe.isFavorite).toList(growable: false)
        : allRecipes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mass'),
        actions: [
          IconButton(
            tooltip: _favoritesOnly ? 'Show all recipes' : 'Show favorites only',
            icon: Icon(_favoritesOnly ? Icons.star : Icons.star_border),
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
          ),
        ],
      ),
      body: visible.isEmpty
          ? _EmptyState(favoritesOnly: _favoritesOnly)
          : ListView.builder(
              padding: const EdgeInsets.only(top: 4, bottom: 96),
              itemCount: visible.length,
              itemBuilder: (context, index) {
                final recipe = visible[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.secondaryContainer,
                      child: Text(recipe.emoji),
                    ),
                    title: Text(
                      recipe.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${recipe.minutes} min · ${recipe.ingredients.length} ingredients',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: recipe.isFavorite
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      icon: Icon(
                        recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: recipe.isFavorite ? Colors.redAccent : null,
                      ),
                      onPressed: () => box.toggleFavorite(recipe.id),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RecipeDetailScreen(recipeId: recipe.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RecipeEditScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New recipe'),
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
          const Text('🍳', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            favoritesOnly ? 'No favorites yet' : 'Your recipe box is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            favoritesOnly
                ? 'Tap the heart on a recipe to save it here.'
                : 'Tap "New recipe" to add your first dish.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
