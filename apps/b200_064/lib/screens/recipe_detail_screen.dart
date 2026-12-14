import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe, required this.box});

  final Recipe recipe;
  final RecipeBox box;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checked = <int>{};

  void _toggleIngredient(int index, bool? value) {
    setState(() {
      if (value ?? false) {
        _checked.add(index);
      } else {
        _checked.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Recipe recipe = widget.recipe;

    return ListenableBuilder(
      listenable: widget.box,
      builder: (BuildContext context, Widget? child) {
        final bool isFavorite = widget.box.isFavorite(recipe.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.category),
            actions: <Widget>[
              IconButton(
                tooltip:
                    isFavorite ? 'Remove from favorites' : 'Add to favorites',
                onPressed: () => widget.box.toggleFavorite(recipe.id),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? colors.primary : null,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              Container(
                height: 160,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      colors.primaryContainer,
                      colors.secondaryContainer,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(recipe.emoji, style: const TextStyle(fontSize: 80)),
              ),
              const SizedBox(height: 16),
              Text(
                recipe.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                recipe.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _InfoChip(
                    icon: Icons.schedule,
                    label: '${recipe.minutes} min',
                  ),
                  _InfoChip(
                    icon: Icons.people_outline,
                    label: '${recipe.servings} servings',
                  ),
                  _InfoChip(
                    icon: Icons.local_fire_department,
                    label: recipe.difficulty.label,
                  ),
                  _InfoChip(icon: Icons.restaurant, label: recipe.category),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Ingredients',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    '${_checked.length}/${recipe.ingredients.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (_checked.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(_checked.clear),
                      child: const Text('Reset'),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < recipe.ingredients.length; i++)
                      CheckboxListTile(
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _checked.contains(i),
                        onChanged: (bool? value) => _toggleIngredient(i, value),
                        title: Text(
                          recipe.ingredients[i],
                          style: TextStyle(
                            decoration: _checked.contains(i)
                                ? TextDecoration.lineThrough
                                : null,
                            color: _checked.contains(i)
                                ? colors.onSurfaceVariant
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Method', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (int i = 0; i < recipe.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: colors.primaryContainer,
                        child: Text(
                          '${i + 1}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            recipe.steps[i],
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Chip(
      avatar: Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
