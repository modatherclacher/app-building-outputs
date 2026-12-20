import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _remove(BuildContext context, Habit habit) {
    final messenger = ScaffoldMessenger.of(context);
    final index = store.removeHabit(habit);
    if (index == -1) return;
    HapticFeedback.lightImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.emoji} ${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.insertHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    return CustomScrollView(
      key: const PageStorageKey('habits-scroll'),
      slivers: [
        const SliverAppBar.large(
          pinned: true,
          title: Text('Habits'),
        ),
        if (habits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                emoji: '📋',
                title: 'No habits yet',
                message:
                    'Create a habit to start building your daily routine.',
                actionLabel: 'Create a habit',
                onAction: () => showAddHabitFlow(context, store),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Your routine',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Check in from Today. Remove a habit any time and undo if you change your mind.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < habits.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _HabitManageCard(
                    habit: habits[i],
                    streak: store.streakFor(habits[i]),
                    best: store.longestStreakFor(habits[i]),
                    onRemove: () => _remove(context, habits[i]),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => showAddHabitFlow(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.streak,
    required this.best,
    required this.onRemove,
  });

  final Habit habit;
  final int streak;
  final int best;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streakLabel =
        streak > 0 ? '$streak day streak' : 'No active streak yet';
    final bestLabel = best > 0 ? '  ·  Best $best' : '';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          EmojiBadge(emoji: habit.emoji, color: habit.color, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$streakLabel$bestLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove ${habit.name}',
            icon: const Icon(Icons.delete_outline_rounded),
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
