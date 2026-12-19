import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmRemove(
    BuildContext context,
    Habit habit,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: const Text('Remove habit?'),
          content: Text(
            '“${habit.name}” and its history will be removed from this device.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.removeHabit(habit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? _) {
        final List<Habit> habits = store.habits;
        final DateTime today = store.today;

        return Scaffold(
          appBar: AppBar(title: const Text('Habits')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    habits.isEmpty
                        ? 'Your habits will live here.'
                        : '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} in your routine',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                const SizedBox(height: 16),
                if (habits.isEmpty) ...<Widget>[
                  EmptyState(
                    icon: Icons.auto_awesome_motion_outlined,
                    title: 'Build your routine',
                    message:
                        'Start with one small habit you can repeat every day. You can add more later.',
                    actionLabel: 'Add a habit',
                    onAction: () => showAddHabitSheet(context, store),
                  ),
                  const SizedBox(height: 20),
                ] else
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitManageCard(
                        habit: habit,
                        today: today,
                        onRemove: () => _confirmRemove(context, habit),
                      ),
                    ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.today,
    required this.onRemove,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.currentStreak(today);
    final int weekCount = habit.completionsInLastDays(today, 7);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: habit.color.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                habit.emoji,
                style: const TextStyle(fontSize: 24),
                textScaler: TextScaler.noScaling,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _Pill(
                        icon: Icons.local_fire_department_rounded,
                        label: streak == 0
                            ? 'No streak yet'
                            : '$streak day${streak == 1 ? '' : 's'}',
                        color: habit.color,
                      ),
                      _Pill(
                        icon: Icons.event_available_rounded,
                        label: '$weekCount of 7 this week',
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove ${habit.name}',
              onPressed: onRemove,
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
