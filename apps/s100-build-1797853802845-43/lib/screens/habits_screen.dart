import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/calm_empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Habit> habits = store.habits;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        Text(
          'Build your routine',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Keep the habits that help and remove the rest. '
          'Tap the checklist to log a day.',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        if (habits.isEmpty)
          CalmEmptyState(
            icon: Icons.spa_rounded,
            title: 'Nothing here yet',
            message: 'Your habits will appear here once you add one.',
            actionLabel: 'Add a habit',
            onAction: () => showAddHabitSheet(context),
          )
        else ...<Widget>[
          FilledButton.icon(
            onPressed: () => showAddHabitSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add habit'),
          ),
          const SizedBox(height: 24),
          Text(
            '${habits.length} habits',
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final Habit habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  title: Text(habit.name),
                  subtitle: Text(
                    '${formatStreak(habit.streak(store.today))} · '
                    '${habit.completions.length} check-ins',
                  ),
                  trailing: IconButton(
                    tooltip: 'Delete ${habit.name}',
                    onPressed: () => _deleteHabit(context, store, habit),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  void _deleteHabit(BuildContext context, HabitStore store, Habit habit) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Habit? removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.lightImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed),
          ),
        ),
      );
  }
}
