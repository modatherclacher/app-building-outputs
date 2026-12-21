import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/formatters.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_scope.dart';
import '../widgets/habit_tile.dart';
import '../widgets/today_progress_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final habits = store.habits;

    if (habits.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        title: 'A calm place for daily habits',
        message:
            'Add your first habit and check it off each day. Small steps add up.',
        actionLabel: 'Add a habit',
        onAction: () => showAddHabitSheet(context),
      );
    }

    final completed = store.completedToday;
    final total = store.totalToday;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          formatFullDate(now),
          style: theme.textTheme.titleMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Text(
          'A little progress every day.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        TodayProgressCard(
          completed: completed,
          total: total,
          progress: store.todayProgress,
          allDone: store.allDoneToday,
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                'Daily checklist',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '$completed of $total done',
                style:
                    theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Tap a habit to check it off for today.',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HabitTile(
              habit: habit,
              done: habit.isDoneOn(now),
              streak: habit.currentStreak(now),
              onToggle: () {
                HapticFeedback.selectionClick();
                store.toggleToday(habit);
              },
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showAddHabitSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ),
      ],
    );
  }
}
