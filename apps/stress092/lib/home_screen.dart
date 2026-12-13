import 'package:flutter/material.dart';

import 'habit_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitStore _store = HabitStore();

  void _toggle(String habitId) => setState(() => _store.toggleToday(habitId));

  Future<void> _confirmAddHabit() async {
    final nameController = TextEditingController();
    final emojiController = TextEditingController(text: '✅');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New habit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Meditate 10 minutes',
              ),
              onSubmitted: (_) => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emojiController,
              maxLength: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24),
              decoration: const InputDecoration(
                labelText: 'Icon (emoji)',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (saved == true) {
      setState(() {
        _store.addHabit(
          nameController.text,
          emoji: emojiController.text.trim().isEmpty
              ? '✅'
              : emojiController.text.trim(),
        );
      });
    }
  }

  void _confirmDelete(Habit habit) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${habit.name}" will be removed from your list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() => _store.removeHabit(habit.id));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final habits = _store.habits;
    final done = _store.doneToday;
    final total = habits.length;
    final progress = _store.progress;
    final yesterdayKey =
        dayKeyFor(DateTime.now().subtract(const Duration(days: 1)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Habits'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _confirmAddHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: total == 0
          ? _EmptyState(onAdd: _confirmAddHabit)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Text(
                  _store.greeting,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Today: $done of $total checked off',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  label: 'Daily progress $done of $total',
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (index, habit) in habits.indexed) ...[
                        if (index > 0) const Divider(height: 1, indent: 16),
                        GestureDetector(
                          onLongPress: () => _confirmDelete(habit),
                          child: CheckboxListTile(
                            value: habit.isDoneOn(_store.todayKey),
                            onChanged: (_) => _toggle(habit.id),
                            secondary: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                habit.emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                            title: Text(
                              habit.name,
                              style: TextStyle(
                                decoration: habit.isDoneOn(_store.todayKey)
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                const Icon(
                                  Icons.local_fire_department,
                                  size: 14,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  _streakLabel(habit, yesterdayKey),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  String _streakLabel(Habit habit, String yesterdayKey) {
    final streak = habit.streak(_store.todayKey, yesterdayKey);
    return streak == 1 ? '1 day streak' : '$streak day streak';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🗒️', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: 12),
          Text(
            'No habits yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Add your first habit to start\nbuilding a streak.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ],
      ),
    );
  }
}
