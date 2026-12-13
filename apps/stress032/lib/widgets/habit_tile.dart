import 'package:flutter/material.dart';

import '../store.dart';

/// A card for one habit: today's checkbox, streak, week strip, delete.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.store,
    required this.habit,
    required this.onDelete,
  });

  final HabitStore store;
  final Habit habit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = habit.isDone(store.today);
    final streak = habit.streak(store.today);
    final streakText =
        streak > 0 ? '$streak-day streak' : 'No streak yet';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          CheckboxListTile(
            value: done,
            onChanged: (_) => store.toggle(habit),
            controlAffinity: ListTileControlAffinity.leading,
            secondary: Icon(habit.icon, color: scheme.primary),
            title: Text(
              habit.name,
              style: TextStyle(
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(streakText),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 4, 8),
            child: Row(
              children: [
                for (var i = 6; i >= 0; i--)
                  _DayDot(
                    store: store,
                    habit: habit,
                    day: store.today.subtract(Duration(days: i)),
                  ),
                const Spacer(),
                IconButton(
                  tooltip: 'Delete habit',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('“${habit.name}” and its history will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) onDelete();
  }
}

/// One tappable day in the last-7-days strip. Tap to toggle that day.
class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.store,
    required this.habit,
    required this.day,
  });

  final HabitStore store;
  final Habit habit;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = dayKey(day) == dayKey(store.today);
    final done = habit.isDone(day);

    return GestureDetector(
      onTap: () => store.toggle(habit, day),
      child: Tooltip(
        message: shortDate(day),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: ShapeDecoration(
                  color: done ? scheme.primary : Colors.transparent,
                  shape: CircleBorder(
                    side: BorderSide(
                      color: done || isToday
                          ? scheme.primary
                          : scheme.outlineVariant,
                      width: isToday ? 2 : 1,
                    ),
                  ),
                ),
                child: done
                    ? Icon(Icons.check, size: 14, color: scheme.onPrimary)
                    : null,
              ),
              const SizedBox(height: 2),
              Text(
                dayLetter(day),
                style: TextStyle(
                  fontSize: 10,
                  color: isToday ? scheme.primary : scheme.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
