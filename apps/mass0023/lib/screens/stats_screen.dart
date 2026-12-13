import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/expense_store.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final totalsByCategory = store.totalsByCategory;
    final grandTotal = store.total;
    final entries = <MapEntry<Category, double>>[
      for (final category in Category.values)
        MapEntry(category, totalsByCategory[category] ?? 0),
    ]..removeWhere((entry) => entry.value <= 0);
    entries.sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart, size: 72),
            SizedBox(height: 16),
            Text(
              'Add some expenses to see\nyour category breakdown.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text('Spending by category',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: entry.key.color.withValues(alpha: 0.15),
                  foregroundColor: entry.key.color,
                  child: Icon(entry.key.icon, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(entry.key.label)),
                          Text('\$${entry.value.toStringAsFixed(2)}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value:
                              grandTotal > 0 ? entry.value / grandTotal : 0,
                          minHeight: 8,
                          color: entry.key.color,
                          backgroundColor:
                              entry.key.color.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
