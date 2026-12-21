import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/formatters.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_scope.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '${habit.name} and its history will be removed from your checklist.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      store.deleteHabit(habit.id);
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Habit deleted')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    if (habits.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        title: 'Start your checklist',
        message:
            'Add a habit you can repeat daily. It will show up on your Today checklist.',
        actionLabel: 'Add a habit',
        onAction: () => showAddHabitSheet(context),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          'Your habits',
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap a habit to check it off for today.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _HabitManageTile(
              habit: habit,
              store: store,
              onDelete: () => _confirmDelete(context, store, habit),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showAddHabitSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
        ),
      ],
    );
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.store,
    required this.onDelete,
  });

  final Habit habit;
  final HabitStore store;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final done = habit.isDoneOn(now);
    final streak = store.currentStreakFor(habit);
    final foreground = done ? scheme.onPrimaryContainer : scheme.onSurface;
    final secondaryForeground = done
        ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;

    void toggle() {
      HapticFeedback.selectionClick();
      store.toggleToday(habit);
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: done ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: toggle,
        isThreeLine: true,
        contentPadding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done
                    ? scheme.surface.withValues(alpha: 0.75)
                    : scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
            ),
            if (done)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 12, color: scheme.onPrimary),
                ),
              ),
          ],
        ),
        title: Text(
          habit.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium
              ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '${done ? 'Done today' : 'Not done today'}\n'
            '${streakLabel(streak, doneToday: done)}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                theme.textTheme.bodySmall?.copyWith(color: secondaryForeground),
          ),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Habit options',
          icon: Icon(
            Icons.more_vert,
            color: done ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
          onSelected: (value) {
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => const [
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline),
                  SizedBox(width: 12),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
