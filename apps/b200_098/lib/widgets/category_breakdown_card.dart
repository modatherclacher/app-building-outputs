import 'package:flutter/material.dart';

import '../models/expense_category.dart';
import '../utils/formatters.dart';

class CategoryBreakdownCard extends StatelessWidget {
  const CategoryBreakdownCard({
    super.key,
    required this.totals,
    required this.total,
  });

  final Map<ExpenseCategory, double> totals;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart_outline, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Spending by category',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < entries.length; index++) ...[
              Row(
                children: [
                  Icon(
                    entries[index].key.icon,
                    size: 16,
                    color: entries[index].key.color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entries[index].key.label,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    formatMoney(entries[index].value),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: total <= 0 ? 0 : entries[index].value / total,
                  minHeight: 5,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: entries[index].key.color,
                ),
              ),
              if (index != entries.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
