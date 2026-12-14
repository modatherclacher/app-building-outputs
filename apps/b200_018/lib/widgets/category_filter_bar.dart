import 'package:flutter/material.dart';

import '../models/expense.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ExpenseCategory? selected;
  final ValueChanged<ExpenseCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: ExpenseCategory.values.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return ChoiceChip(
              label: const Text('All'),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            );
          }
          final category = ExpenseCategory.values[index - 1];
          final isSelected = selected == category;
          return ChoiceChip(
            avatar: Icon(
              category.icon,
              size: 18,
              color: isSelected ? category.color : scheme.onSurfaceVariant,
            ),
            label: Text(category.label),
            selected: isSelected,
            selectedColor: category.color.withValues(alpha: 0.16),
            onSelected: (_) => onSelected(category),
          );
        },
      ),
    );
  }
}
