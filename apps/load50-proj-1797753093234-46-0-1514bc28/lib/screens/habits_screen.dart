import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final List<Habit> habits = store.habits;
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: <Widget>[
          Expanded(
            child: CustomScrollView(
              slivers: <Widget>[
                const SliverAppBar.large(
                  title: Text('My habits'),
                  pinned: true,
                ),
                if (habits.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.auto_awesome_motion_outlined,
                      title: 'Build your routine',
                      message: 'Create habits you want to repeat. '
                          'You can edit or remove them any time.',
                      actionLabel: 'Create a habit',
                      onAction: () => showHabitEditorSheet(context),
                    ),
                  )
                else ...<Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        habits.length == 1
                            ? '1 habit. Tap a habit to edit it.'
                            : '${habits.length} habits. Tap a habit to edit it.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    sliver: SliverList.builder(
                      itemCount: habits.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Habit habit = habits[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ManageHabitTile(
                            habit: habit,
                            onEdit: () =>
                                showHabitEditorSheet(context, habit: habit),
                            onDelete: () => _deleteHabit(context, store, habit),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (habits.isNotEmpty)
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => showHabitEditorSheet(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _deleteHabit(BuildContext context, HabitStore store, Habit habit) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final int index = store.removeHabit(habit);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        persist: false,
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.insertHabit(habit, index),
        ),
      ),
    );
  }
}

class _ManageHabitTile extends StatelessWidget {
  const _ManageHabitTile({
    required this.habit,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final Color accent = HabitPalette.accent(habit.color, theme.brightness);
    final int streak = store.currentStreak(habit);
    final int total = habit.totalCheckIns;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$streak day streak · $total check-ins',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Habit options',
                icon: Icon(Icons.more_vert_rounded,
                    color: scheme.onSurfaceVariant),
                onSelected: (_HabitAction action) {
                  if (action == _HabitAction.edit) {
                    onEdit();
                  } else {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) {
                  return <PopupMenuEntry<_HabitAction>>[
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.edit,
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.edit_outlined, size: 20),
                          const SizedBox(width: 12),
                          Text('Edit', style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HabitAction>(
                      value: _HabitAction.delete,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded,
                              size: 20, color: scheme.error),
                          const SizedBox(width: 12),
                          Text(
                            'Delete',
                            style: theme.textTheme.bodyLarge
                                ?.copyWith(color: scheme.error),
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
