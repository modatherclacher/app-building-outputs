import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_scope.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _addHabit(BuildContext context) async {
    final HabitStore store = HabitScope.of(context);
    final HabitDraft? draft = await showHabitEditorSheet(context);
    if (draft == null) {
      return;
    }
    store.addHabit(name: draft.name, icon: draft.icon, color: draft.color);
    HapticFeedback.mediumImpact();
  }

  Future<void> _editHabit(BuildContext context, Habit habit) async {
    final HabitStore store = HabitScope.of(context);
    final HabitDraft? draft =
        await showHabitEditorSheet(context, habit: habit);
    if (draft == null) {
      return;
    }
    store.updateHabit(
      habit,
      name: draft.name,
      icon: draft.icon,
      color: draft.color,
    );
    HapticFeedback.mediumImpact();
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final HabitStore store = HabitScope.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final int index = store.removeHabit(habit);
    if (index < 0) {
      return;
    }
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final List<Habit> habits = store.habits;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Habits',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () => _addHabit(context),
            tooltip: 'New habit',
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: habits.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _addHabit(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New habit'),
            ),
      body: habits.isEmpty
          ? EmptyState(
              icon: Icons.view_list_rounded,
              title: 'No habits yet',
              message:
                  'Create a habit to start building your daily routine. You can edit or remove it anytime.',
              actionLabel: 'Add a habit',
              onAction: () => _addHabit(context),
            )
          : SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Your routine',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${habits.length} active',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap a habit to check it off. Use the menu to edit or delete.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitTile(
                        habit: habit,
                        showMenu: true,
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          store.toggleToday(habit);
                        },
                        onEdit: () => _editHabit(context, habit),
                        onDelete: () => _deleteHabit(context, habit),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
