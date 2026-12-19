import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete ${habit.name}?'),
          content: const Text(
            'Its check-in history will be removed too. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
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
    if (confirmed != true) return;

    store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${habit.name} deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          'Build routines that fit your day. Tap a habit to edit it.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        if (store.isEmpty)
          EmptyState(
            icon: Icons.playlist_add_check_circle_outlined,
            title: 'No habits yet',
            message:
                'Start with one or two habits you can repeat every day. You can always add more later.',
            action: FilledButton.icon(
              onPressed: () => showHabitEditor(context, store),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create your first habit'),
            ),
            secondaryAction: OutlinedButton.icon(
              onPressed: () {
                store.addStarterHabits();
                HapticFeedback.lightImpact();
              },
              icon: const Icon(Icons.auto_awesome_outlined),
              label: const Text('Use starter habits'),
            ),
          )
        else ...[
          SectionTitle(
            'Your habits',
            trailing: Text(
              '${store.totalHabits} total',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final habit in store.habits) ...[
            HabitManageTile(
              habit: habit,
              today: store.today,
              onEdit: () => showHabitEditor(context, store, habit: habit),
              onDelete: () => _confirmDelete(context, habit),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => showHabitEditor(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ],
      ],
    );
  }
}
