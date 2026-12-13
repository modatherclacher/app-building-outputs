import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final total = store.habits.length;
    final done = store.doneTodayCount;
    final textTheme = Theme.of(context).textTheme;
    final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              done == total ? 'All done for today! 🎉' : '$done of $total done today',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              done == 0
                  ? 'Check off your first habit to get started.'
                  : 'Small steps add up. Keep going!',
              style: textTheme.bodySmall?.copyWith(color: onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}
