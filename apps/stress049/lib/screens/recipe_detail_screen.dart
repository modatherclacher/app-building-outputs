import 'package:flutter/material.dart';

import '../models/recipe.dart';
import 'home_screen.dart';

class DetailRoute extends StatelessWidget {
  const DetailRoute({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final box = RecipeBoxScope.of(context);
    return ListenableBuilder(
      listenable: box,
      builder: (context, _) {
        final recipe = box.byId(recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Recipe removed')),
            body: const Center(child: Text('This recipe is no longer saved.')),
          );
        }
        return _RecipeDetailView(recipe: recipe);
      },
    );
  }
}

class _RecipeDetailView extends StatelessWidget {
  const _RecipeDetailView({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final box = RecipeBoxScope.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            tooltip: recipe.isFavorite
                ? 'Remove from favorites'
                : 'Add to favorites',
            icon: Icon(
              recipe.isFavorite ? Icons.star : Icons.star_border,
              color: recipe.isFavorite ? Colors.amber : null,
            ),
            onPressed: () => box.toggleFavorite(recipe.id),
          ),
          IconButton(
            tooltip: 'Delete recipe',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              box.removeRecipe(recipe.id);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(emojiForCategory(recipe.category),
              style: textTheme.displayLarge),
          const SizedBox(height: 8),
          Text(
            recipe.category,
            style: textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text('Ingredients', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          if (recipe.ingredients.isEmpty)
            Text('No ingredients listed yet.', style: textTheme.bodyMedium)
          else
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final ingredient in recipe.ingredients)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.circle, size: 8),
                      title: Text(ingredient),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text('Steps', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          if (recipe.steps.isEmpty)
            Text('No steps written yet — cook freely!',
                style: textTheme.bodyMedium)
          else
            ...recipe.steps.asMap().entries.map(
                  (entry) => ListTile(
                    leading: CircleAvatar(child: Text('${entry.key + 1}')),
                    title: Text(entry.value),
                  ),
                ),
        ],
      ),
    );
  }
}
