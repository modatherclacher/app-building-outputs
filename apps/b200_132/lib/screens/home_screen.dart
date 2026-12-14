import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../widgets/add_habit_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HabitTracker _tracker = HabitTracker();

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  Future<void> _addHabit() async {
    final result = await showDialog<NewHabit>(
      context: context,
      builder: (context) => const AddHabitDialog(),
    );
    if (result != null) {
      _tracker.addHabit(result.name, result.emoji);
    }
  }

  Future<void> _removeHabit(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('“${habit.name}” will be removed from your checklist.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _tracker.removeHabit(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tracker,
      builder: (context, _) {
        final habits = _tracker.habits;
        return Scaffold(
          appBar: AppBar(title: const Text('Habit Tracker')),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: _ProgressCard(tracker: _tracker),
                ),
                Expanded(
                  child: habits.isEmpty
                      ? _EmptyState(onAdd: _addHabit)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: habits.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final habit = habits[index];
                            return _HabitTile(
                              habit: habit,
                              today: _tracker.today,
                              onToggle: () => _tracker.toggle(habit),
                              onDelete: () => _removeHabit(habit),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addHabit,
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = tracker.totalCount;
    final done = tracker.completedCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatDate(tracker.today),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onPrimaryContainer.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            total == 0 ? 'No habits yet' : '$done of $total complete',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: tracker.progress,
              minHeight: 10,
              backgroundColor:
                  colors.onPrimaryContainer.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tracker.isAllDone
                ? 'All done — great work today!'
                : total == 0
                    ? 'Add a habit to start your daily checklist.'
                    : 'Small steps every day add up.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onPrimaryContainer.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.today,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final completed = habit.isCompletedOn(today);
    final streak = habit.streak(today);

    return Dismissible(
      key: ValueKey<String>('habit-${habit.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      child: Material(
        color: completed
            ? colors.secondaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onToggle,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: colors.surface,
            child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          ),
          title: Text(
            habit.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              decoration: completed ? TextDecoration.lineThrough : null,
              color:
                  completed ? colors.onSecondaryContainer : colors.onSurface,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              streak > 0 ? '🔥 $streak-day streak' : 'Start a streak today',
              style: theme.textTheme.bodySmall?.copyWith(
                color: completed
                    ? colors.onSecondaryContainer.withValues(alpha: 0.8)
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
          trailing: IconButton(
            onPressed: onToggle,
            tooltip: completed ? 'Mark as not done' : 'Mark as done',
            icon: Icon(
              completed ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 30,
              color: completed ? colors.primary : colors.outline,
            ),
          ),
        ),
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
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.checklist_rtl,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Your checklist is empty',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first habit and build momentum one day at a time.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
