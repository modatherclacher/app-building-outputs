import 'package:flutter/material.dart';

import 'recipe_detail_screen.dart';
import '../state/recipe_box.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: box,
      builder: (context, _) {
        final recipes = box.visibleRecipes;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: [
              IconButton(
                tooltip: 'Show favorites only',
                onPressed: box.toggleFavoritesOnly,
                icon: Icon(
                  box.showFavoritesOnly ? Icons.star : Icons.star_border,
                ),
              ),
            ],
          ),
          body: recipes.isEmpty
              ? Center(
                  child: Text(
                    box.showFavoritesOnly
                        ? 'No favorites yet.'
                        : 'No recipes yet.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  itemCount: recipes.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final recipe = recipes[index];
                    final isFavorite = box.isFavorite(recipe.id);
                    return Card(
                      child: ListTile(
                        leading: Text(
                          recipe.emoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                        title: Text(
                          recipe.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${recipe.minutes} min · ${recipe.servings} servings',
                        ),
                        trailing: IconButton(
                          tooltip:
                              isFavorite ? 'Remove favorite' : 'Add favorite',
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                          onPressed: () => box.toggleFavorite(recipe.id),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RecipeDetailScreen(
                                box: box,
                                recipe: recipe,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
