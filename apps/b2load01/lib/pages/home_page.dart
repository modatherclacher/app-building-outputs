import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;
        return Scaffold(
          appBar: AppBar(title: const Text('Habit Tracker')),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddDialog(context),
            tooltip: 'Add habit',
            child: const Icon(Icons.add),
          ),
          body: habits.isEmpty
              ? _EmptyState(onAdd: () => _showAddDialog(context))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _ProgressHeader(store: store),
                    const SizedBox(height: 8),
                    for (final habit in habits)
                      _HabitTile(habit: habit, store: store),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New habit'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Meditate 10 minutes',
          ),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) {
      store.addHabit(name);
    }
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _formatToday(DateTime.now()),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${store.doneToday} of ${store.habits.length} completed today',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: store.todayProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatToday(DateTime now) {
  const weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];
  return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = habit.isDoneOn(DateTime.now());
    final streak = habit.currentStreak();
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: theme.colorScheme.errorContainer,
        child: Icon(Icons.delete_outline,
            color: theme.colorScheme.onErrorContainer),
      ),
      onDismissed: (_) {
        store.removeHabit(habit.id);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('"${habit.name}" removed')));
      },
      child: CheckboxListTile(
        value: done,
        onChanged: (_) => store.toggleToday(habit.id),
        title: Text(
          habit.name,
          style: done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.outline,
                )
              : null,
        ),
        secondary: streak > 0
            ? Chip(
                label: Text('🔥 $streak'),
                visualDensity: VisualDensity.compact,
              )
            : Icon(Icons.radio_button_unchecked, color: theme.colorScheme.outline),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.checklist_rounded,
              size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text('No habits yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Add a habit and check it off\nevery day to build a streak.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}
