import 'package:flutter/material.dart';

import 'models.dart';
import 'store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HabitStore _store = HabitStore();
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    _store.dispose();
    super.dispose();
  }

  Future<void> _addHabit() async {
    _textController.clear();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New habit'),
        content: TextField(
          controller: _textController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g. Meditate for 5 minutes',
          ),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(_textController.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (!mounted || name == null) return;
    _store.addHabit(name);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final habits = _store.habits;
        final today = DateTime.now();
        return Scaffold(
          appBar: AppBar(title: const Text('Stress stress052')),
          floatingActionButton: FloatingActionButton(
            onPressed: _addHabit,
            tooltip: 'Add habit',
            child: const Icon(Icons.add),
          ),
          body: habits.isEmpty
              ? const _EmptyState()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _ProgressHeader(
                      done: _store.completedToday,
                      total: habits.length,
                      today: today,
                    ),
                    const SizedBox(height: 8),
                    for (final habit in habits)
                      _HabitTile(
                        key: ValueKey<String>(habit.id),
                        habit: habit,
                        today: today,
                        onToggle: () => _store.toggleToday(habit.id),
                        onDelete: () => _store.removeHabit(habit.id),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.done,
    required this.total,
    required this.today,
  });

  final int done;
  final int total;
  final DateTime today;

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
              '${weekdayNames[today.weekday - 1]}, '
              '${monthNames[today.month - 1]} ${today.day}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$done of $total done today',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.key,
    required this.habit,
    required this.today,
    required this.onToggle,
    required this.onDelete,
  });

  final Key key;
  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final done = habit.isDoneOn(today);
    final streak = habit.streakFor(today);
    final theme = Theme.of(context);
    return Dismissible(
      key: key,
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: theme.colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete habit?'),
            content: Text('Remove "${habit.name}" from your checklist?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Card(
        child: CheckboxListTile(
          value: done,
          onChanged: (_) => onToggle(),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            habit.name,
            style: TextStyle(
              decoration:
                  done ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          subtitle: Text(
            streak > 0 ? '🔥 $streak-day streak' : 'Check off to start a streak',
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 72,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text('No habits yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add your first habit.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
