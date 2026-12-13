import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_dialog.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitStore _store = HabitStore();

  Future<void> _addHabit() async {
    final result = await showAddHabitDialog(context);
    if (result == null) return;
    _store.addHabit(result.$1, result.$2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mass mass0012')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (_store.habits.isEmpty) {
            return _EmptyState(onAdd: _addHabit);
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: _store.habits.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return ProgressHeader(store: _store);
              }
              final habit = _store.habits[index - 1];
              return HabitTile(
                key: ValueKey(habit.id),
                habit: habit,
                onToggle: () => _store.toggleToday(habit.id),
                onDelete: () => _store.removeHabit(habit.id),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🌤️', style: textTheme.displayMedium),
          const SizedBox(height: 8),
          Text('No habits yet', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Add your first habit and it will show up\non today\'s checklist.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ],
      ),
    );
  }
}
