import 'package:flutter/material.dart';

import '../recipe.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.box, required this.recipeId});

  final RecipeBox box;
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: box,
      builder: (context, _) {
        final recipe = box.recipeById(recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Recipe')),
            body: const Center(child: Text('Recipe not found.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                tooltip: 'Toggle favorite',
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: recipe.isFavorite ? Colors.redAccent : null,
                ),
                onPressed: () => box.toggleFavorite(recipe.id),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(recipe.description, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 24),
              _sectionTitle(context, 'Ingredients'),
              if (recipe.ingredients.isEmpty)
                const Text('No ingredients yet.')
              else
                ...recipe.ingredients.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text('•  $item'),
                  ),
                ),
              const SizedBox(height: 16),
              _sectionTitle(context, 'Steps'),
              if (recipe.steps.isEmpty)
                const Text('No steps yet.')
              else
                ...List.generate(
                  recipe.steps.length,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text('${index + 1}.  ${recipe.steps[index]}'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}
