import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../date_helpers.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(
    BuildContext context,
    Habit habit,
  ) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    HapticFeedback.mediumImpact();
    store.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${habit.name} deleted')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final DateTime today = store.today;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                'Your habits',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Small actions, repeated gently. Review each habit and its last seven days.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            if (habits.isEmpty)
              _EmptyHabits(onAdd: () => showAddHabitSheet(context, store))
            else
              for (final Habit habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HabitOverviewCard(
                    habit: habit,
                    today: today,
                    onDelete: () => _confirmDelete(context, habit),
                  ),
                ),
            if (habits.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => showAddHabitSheet(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New habit'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HabitOverviewCard extends StatelessWidget {
  const _HabitOverviewCard({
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
    final bool isDark = theme.brightness == Brightness.dark;
    final Color iconBackground = Color.alphaBlend(
      habit.accent.withValues(alpha: isDark ? 0.28 : 0.14),
      scheme.surfaceContainerHighest,
    );
    final int streak = habit.currentStreak(today);
    final int checkIns = habit.totalCheckIns;
    final String streakLabel =
        streak == 0 ? 'No streak yet' : '$streak day${streak == 1 ? '' : 's'} in a row';
    final String summary =
        '$streakLabel · $checkIns check-in${checkIns == 1 ? '' : 's'}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(habit.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          summary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete ${habit.name}',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _WeekDots(habit: habit, today: today),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<DateTime> days = lastDays(today, 7);
    final Color checkColor =
        ThemeData.estimateBrightnessForColor(habit.accent) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return Row(
      children: <Widget>[
        for (final DateTime day in days)
          Expanded(
            child: Semantics(
              label:
                  '${weekdayLetter(day)} ${day.day}: ${habit.isDone(day) ? 'complete' : 'not complete'}',
              child: Column(
                children: <Widget>[
                  Text(
                    weekdayLetter(day),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: dayKey(day) == dayKey(today)
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight: dayKey(day) == dayKey(today)
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: habit.isDone(day)
                          ? habit.accent
                          : scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dayKey(day) == dayKey(today)
                            ? scheme.primary
                            : habit.isDone(day)
                                ? Colors.transparent
                                : scheme.outlineVariant,
                        width: dayKey(day) == dayKey(today) ? 2 : 1,
                      ),
                    ),
                    child: habit.isDone(day)
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: checkColor,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.checklist_rounded,
              size: 32,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No habits yet',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Add one small habit and it will appear on your daily checklist.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create a habit'),
          ),
        ],
      ),
    );
  }
}
