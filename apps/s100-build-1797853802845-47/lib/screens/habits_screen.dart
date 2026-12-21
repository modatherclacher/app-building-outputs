import 'package:flutter/material.dart';

import '../habit_tracker.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tracker = HabitScope.of(context);
    final habits = tracker.habits;

    final children = <Widget>[
      Text(
        'Habits that fit your day',
        style: theme.textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(
        'Tap a habit to change its name, icon, color, or note.',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 20),
      if (habits.isEmpty) ...[
        EmptyState(
          icon: Icons.checklist_rounded,
          title: 'No habits yet',
          message:
              'Add one small action you would like to repeat each day. You can always change it later.',
          actionLabel: 'Create a habit',
          onAction: () => openHabitEditor(context),
        ),
      ] else ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                'Your daily habits',
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${habits.length} total',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < habits.length; index++) ...[
          Builder(
            builder: (context) {
              final habit = habits[index];
              return HabitTile(
                habit: habit,
                completed: tracker.isCompleted(habit),
                streak: tracker.habitStreak(habit),
                strikeThrough: false,
                semanticsLabel: 'Edit ${habit.name}',
                onTap: () => openHabitEditor(context, habit: habit),
                trailing: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 21,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
          if (index != habits.length - 1) const SizedBox(height: 12),
        ],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => openHabitEditor(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ),
      ],
      const SizedBox(height: 28),
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Habits'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                onPressed: () => openHabitEditor(context),
                tooltip: 'Add habit',
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate(children),
          ),
        ),
      ],
    );
  }
}
