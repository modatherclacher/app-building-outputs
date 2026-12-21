import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/streak_pill.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Add habit',
            onPressed: () => showAddHabitSheet(context),
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: habits.isEmpty
          ? EmptyState(
              emoji: '🧺',
              title: 'An empty list, a fresh start',
              message:
                  'Add a habit you can repeat in a few minutes. Small steps are easier to keep.',
              actionLabel: 'Add your first habit',
              onAction: () => showAddHabitSheet(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: <Widget>[
                Text(
                  'Your 14 day reset',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Check in on the Today tab. Remove a habit from its menu when it no longer serves you.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                ...habits.map((Habit habit) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitManageCard(
                      habit: habit,
                      today: store.today,
                      onDelete: () => _confirmDelete(context, store, habit),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add habit'),
                ),
              ],
            ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove this habit?'),
          content: Text(
            '${habit.name} and its check-ins will be removed for this session.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      HapticFeedback.mediumImpact();
      store.removeHabit(habit.id);
    }
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.today,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isDoneOn(today);
    final int streak = habit.currentStreak(today);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 21)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  done ? 'Done today' : 'Not checked in today',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StreakPill(days: streak),
          PopupMenuButton<String>(
            tooltip: 'Habit options',
            icon: Icon(
              Icons.more_vert,
              color: scheme.onSurfaceVariant,
            ),
            onSelected: (String value) {
              if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (BuildContext context) {
              return <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.delete_outline),
                      SizedBox(width: 8),
                      Text('Remove habit'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }
}
