import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import 'add_recipe_sheet.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final box = RecipeBoxScope.of(context);
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? box.recipes
        : box.recipes
            .where(
              (recipe) =>
                  recipe.title.toLowerCase().contains(query) ||
                  recipe.category.toLowerCase().contains(query),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddRecipeSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search recipes',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(hasRecipes: box.recipes.isNotEmpty)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        _RecipeCard(recipe: filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final box = RecipeBoxScope.of(context);
    final favorite = box.isFavorite(recipe.id);
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Hero(
          tag: recipe.id,
          child: CircleAvatar(
            backgroundColor:
                Theme.of(context).colorScheme.primaryContainer,
            child: Text(recipe.emoji),
          ),
        ),
        title: Text(recipe.title),
        subtitle: Text(
          '${recipe.category} · ${recipe.minutes} min · '
          '${recipe.ingredients.length} ingredients',
        ),
        trailing: IconButton(
          icon: Icon(
            favorite ? Icons.star_rounded : Icons.star_outline_rounded,
            color: favorite ? primary : null,
          ),
          tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
          onPressed: () => box.toggleFavorite(recipe.id),
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => RecipeDetailScreen(recipe: recipe),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasRecipes});

  final bool hasRecipes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          hasRecipes
              ? 'No recipes match your search.'
              : 'Your recipe box is empty.\n'
                  'Tap "Add recipe" to save your first one.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: theme.colorScheme.outline),
        ),
      ),
    );
  }
}
