import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_scope.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasHabits = store.habits.isNotEmpty;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Habits'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                hasHabits
                    ? '${store.habits.length} ${store.habits.length == 1 ? 'habit' : 'habits'}, one day at a time.'
                    : 'Build your personal daily checklist.',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (!hasHabits)
                const _EmptyHabits()
              else ...<Widget>[
                for (final habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitManageTile(
                      key: ValueKey<String>(habit.id),
                      habit: habit,
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({super.key, required this.habit});

  final Habit habit;

  void _delete(BuildContext context, HabitStore store) {
    final messenger = ScaffoldMessenger.of(context);
    final index = store.removeHabit(habit);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            HapticFeedback.selectionClick();
            store.restoreHabit(habit, index);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final accent = habitColor(scheme, habit.colorIndex);
    final streak = habit.currentStreak(today);
    final weekCount = habit.countInLastDays(today, 7);
    final streakLabel = streak > 0 ? '$streak-day streak' : 'No active streak';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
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
                  '$streakLabel, $weekCount of 7 this week',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Habit options',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'delete') {
                _delete(context, store);
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.delete_outline_rounded, color: scheme.error),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'Delete habit',
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits();

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 34,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No habits yet',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start with one thing you want to do every day. You can always add more later.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => showAddHabitSheet(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create a habit'),
          ),
        ],
      ),
    );
  }
}
