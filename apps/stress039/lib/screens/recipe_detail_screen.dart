import 'package:flutter/material.dart';

import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.box, required this.recipeId});

  final RecipeBox box;
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: box,
      builder: (context, _) {
        final recipe = box.recipeById(recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Recipe')),
            body: const Center(child: Text('This recipe was removed.')),
          );
        }
        final favorite = box.isFavorite(recipe.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                tooltip: 'Favorite',
                icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                onPressed: () => box.toggleFavorite(recipe.id),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  box.remove(recipe.id);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Text(recipe.emoji, style: const TextStyle(fontSize: 72)),
              ),
              const SizedBox(height: 8),
              Text(
                recipe.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Chip(
                    avatar: const Icon(Icons.timer_outlined, size: 18),
                    label: Text('${recipe.minutes} min'),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    avatar: const Icon(Icons.group_outlined, size: 18),
                    label: Text('${recipe.servings} servings'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
              for (final ingredient in recipe.ingredients)
                Card(
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(ingredient),
                  ),
                ),
              const SizedBox(height: 8),
              Text('Steps', style: Theme.of(context).textTheme.titleLarge),
              for (var i = 0; i < recipe.steps.length; i++)
                ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(recipe.steps[i]),
                ),
            ],
          ),
        );
      },
    );
  }
}
