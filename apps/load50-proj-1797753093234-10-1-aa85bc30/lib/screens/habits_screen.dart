import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tint.dart';
import '../widgets/week_strip.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    final index = store.indexOf(habit.id);
    if (index < 0) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    store.removeHabit(habit.id);
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = dateOnly(DateTime.now());

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: <Widget>[
        Text(
          'Build routines one day at a time.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          EmptyState(
            icon: Icons.playlist_add_check_circle_outlined,
            title: 'No habits yet',
            message: 'Create a habit to start tracking your daily wins.',
            actionLabel: 'Create a habit',
            onAction: () => showAddHabitSheet(context, store),
          )
        else
          for (var i = 0; i < habits.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HabitCard(
                habit: habits[i],
                index: i,
                today: today,
                store: store,
                onDelete: () => _deleteHabit(context, habits[i]),
              ),
            ),
      ],
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.index,
    required this.today,
    required this.store,
    required this.onDelete,
  });

  final Habit habit;
  final int index;
  final DateTime today;
  final HabitStore store;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDoneOn(today);
    final streak = habit.streak(today);
    final weekCount = habit.completedInLastDays(today, 7);
    final streakLabel = '$streak day streak · $weekCount of 7 this week';

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          store.toggleToday(habit.id);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: habitTint(scheme, index),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streakLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    WeekStrip(habit: habit, today: today),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Habit options',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (String value) {
                  if (value == 'toggle') {
                    HapticFeedback.selectionClick();
                    store.toggleToday(habit.id);
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'toggle',
                    child: Row(
                      children: <Widget>[
                        Icon(
                          done ? Icons.remove_done_rounded : Icons.done_rounded,
                        ),
                        const SizedBox(width: 12),
                        Text(done ? 'Mark not done' : 'Mark done'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline_rounded, color: scheme.error),
                        const SizedBox(width: 12),
                        Text('Delete', style: TextStyle(color: scheme.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
