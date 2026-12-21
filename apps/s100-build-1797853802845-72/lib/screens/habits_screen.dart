import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/calm_empty_state.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditHabit,
    required this.onDeleteHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;
  final ValueChanged<Habit> onDeleteHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;
    final DateTime today = DateTime.now();

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          pinned: true,
          title: const Text('Habits'),
          actions: <Widget>[
            IconButton(
              tooltip: 'New habit',
              onPressed: onAddHabit,
              icon: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Build a short list you can return to every day.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                if (habits.isEmpty)
                  CalmEmptyState(
                    icon: Icons.playlist_add_check_circle_rounded,
                    title: 'No habits yet',
                    message:
                        'Start with one small action. You can add more when '
                        'the first one feels natural.',
                    actionLabel: 'Create your first habit',
                    onAction: onAddHabit,
                  )
                else ...<Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Your habits',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${habits.length} active',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (int index = 0; index < habits.length; index++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: index == habits.length - 1 ? 0 : 12,
                      ),
                      child: _HabitManageCard(
                        habit: habits[index],
                        today: today,
                        onEdit: () => onEditHabit(habits[index]),
                        onDelete: () => onDeleteHabit(habits[index]),
                      ),
                    ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tap a habit to edit it, or use the menu to remove it.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.today,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = HabitTone.accent(context, habit.toneIndex);
    final int weeklyCount = habit.completionsInLast(today, 7);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: HabitTone.soft(context, habit.toneIndex),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(habit.icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Daily, $weeklyCount check-ins this week',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (_HabitAction action) {
                  switch (action) {
                    case _HabitAction.edit:
                      onEdit();
                      break;
                    case _HabitAction.delete:
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (BuildContext context) {
                  return <PopupMenuEntry<_HabitAction>>[
                    const PopupMenuItem<_HabitAction>(
                      value: _HabitAction.edit,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_rounded, size: 20),
                          SizedBox(width: 12),
                          Text('Edit habit'),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.delete,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Delete habit',
                            style: TextStyle(color: scheme.error),
                          ),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
