import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_store.dart';

/// Full-screen recipe view: ingredients you can check off and numbered steps.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.store,
    required this.recipeId,
  });

  final RecipeStore store;
  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checkedIngredients = <int>{};

  Future<void> _confirmDelete(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('“${recipe.title}” will be removed from your box.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) {
      return;
    }
    Navigator.of(context).pop();
    widget.store.remove(recipe.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final recipe = widget.store.byId(widget.recipeId);
        if (recipe == null) {
          return const Scaffold(
            body: Center(child: Text('Recipe not found.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                tooltip: recipe.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                icon: Icon(
                  recipe.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                ),
                color: recipe.isFavorite
                    ? Theme.of(context).colorScheme.primary
                    : null,
                onPressed: () => widget.store.toggleFavorite(recipe.id),
              ),
              IconButton(
                tooltip: 'Delete recipe',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(recipe),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Center(
                child: Text(
                  recipe.emoji,
                  style: const TextStyle(fontSize: 64),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  recipe.description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _MetaChip(
                    icon: Icons.schedule,
                    label: '${recipe.minutes} min',
                  ),
                  _MetaChip(
                    icon: Icons.restaurant,
                    label: '${recipe.servings} servings',
                  ),
                  _MetaChip(
                    icon: Icons.format_list_bulleted,
                    label: '${recipe.ingredients.length} ingredients',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                icon: Icons.shopping_cart_outlined,
                title: 'Ingredients',
              ),
              if (recipe.ingredients.isEmpty)
                const Text('No ingredients listed yet.')
              else
                ...List.generate(recipe.ingredients.length, (index) {
                  final checked = _checkedIngredients.contains(index);
                  return CheckboxListTile(
                    value: checked,
                    onChanged: (value) => setState(() {
                      if (value ?? false) {
                        _checkedIngredients.add(index);
                      } else {
                        _checkedIngredients.remove(index);
                      }
                    }),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      recipe.ingredients[index],
                      style: TextStyle(
                        decoration:
                            checked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 16),
              _SectionHeader(icon: Icons.soup_kitchen_outlined, title: 'Steps'),
              if (recipe.steps.isEmpty)
                const Text('No steps written yet.')
              else
                ...List.generate(recipe.steps.length, (index) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      child: Text('${index + 1}'),
                    ),
                    title: Text(recipe.steps[index]),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
