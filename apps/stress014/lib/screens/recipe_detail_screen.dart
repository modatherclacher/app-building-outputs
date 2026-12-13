import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final box = RecipeBoxScope.of(context);
    final favorite = box.isFavorite(recipe.id);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              favorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: favorite ? colorScheme.primary : null,
            ),
            onPressed: () => box.toggleFavorite(recipe.id),
          ),
          IconButton(
            tooltip: 'Delete recipe',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, box),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: recipe.id,
            child: Text(recipe.emoji,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 72)),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(Icons.schedule,
                  size: 18, color: colorScheme.primary),
              label: Text('${recipe.category} · ${recipe.minutes} min'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Ingredients', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          for (final ingredient in recipe.ingredients)
            ListTile(
              dense: true,
              leading: Icon(Icons.check_circle_outline,
                  size: 20, color: colorScheme.primary),
              title: Text(ingredient),
              contentPadding: EdgeInsets.zero,
            ),
          const SizedBox(height: 16),
          Text('Steps', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          for (final entry in recipe.steps.asMap().entries)
            ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 12,
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  '${entry.key + 1}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              title: Text(entry.value),
              contentPadding: EdgeInsets.zero,
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, RecipeBox box) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('Remove "${recipe.title}" from your recipe box?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      box.remove(recipe.id);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}
