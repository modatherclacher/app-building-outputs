import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" will be removed from your checklist. This cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      HapticFeedback.mediumImpact();
      store.removeHabit(habit.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${habit.name} removed')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final weekDays = store.lastSevenDays;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(
            pinned: true,
            title: Text('Habits'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                  child: Text(
                    habits.isEmpty
                        ? 'Build a routine that fits your day.'
                        : '${habits.length} habit${habits.length == 1 ? '' : 's'} in your routine',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.auto_awesome_rounded,
                    title: 'No habits yet',
                    message:
                        'Create a small daily habit you can finish in a few minutes.',
                    actionLabel: 'New habit',
                    onAction: () {
                      HapticFeedback.selectionClick();
                      onAddHabit();
                    },
                  )
                else ...<Widget>[
                  for (var i = 0; i < habits.length; i++) ...<Widget>[
                    _HabitRow(
                      habit: habits[i],
                      streak: habits[i].streakOn(store.today),
                      weeklyDone: habits[i].doneCountFor(weekDays),
                      weeklyTotal: weekDays.length,
                      onDelete: () => _confirmDelete(context, habits[i]),
                    ),
                    if (i != habits.length - 1) const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onAddHabit();
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.streak,
    required this.weeklyDone,
    required this.weeklyTotal,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int weeklyDone;
  final int weeklyTotal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habitColors = theme.extension<HabitColors>()!;
    final fraction = weeklyTotal == 0 ? 0.0 : weeklyDone / weeklyTotal;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  streak > 0
                      ? '$streak day streak - $weeklyDone of $weeklyTotal this week'
                      : '$weeklyDone of $weeklyTotal days this week',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 6,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: habitColors.success,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete ${habit.name}',
            icon: Icon(Icons.delete_outline_rounded),
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
