import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/part_badge.dart';

enum _HabitMenuAction { edit, delete }

class HabitsView extends StatelessWidget {
  const HabitsView({super.key, required this.controller});

  final HabitController controller;

  void _removeHabit(BuildContext context, Habit habit) {
    final messenger = ScaffoldMessenger.of(context);
    final deletion = controller.removeHabit(habit.id);
    if (deletion == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed.'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            controller.restoreHabit(deletion);
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final habits = controller.habits;

        return CustomScrollView(
          key: const PageStorageKey('habits-scroll'),
          slivers: [
            const SliverAppBar.large(
              pinned: true,
              automaticallyImplyLeading: false,
              title: Text('Habits'),
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.track_changes_rounded,
                  title: 'No habits yet',
                  message:
                      'Add a small daily habit and it will show up on your '
                      'checklist, ready to repeat each day.',
                  action: FilledButton.icon(
                    onPressed: () => showHabitEditor(context, controller),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Small routines, repeated daily. Tap a habit to edit '
                        'it, or use its menu to remove it.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => showHabitEditor(context, controller),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Semantics(
                    header: true,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Your routines',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          habits.length == 1
                              ? '1 habit'
                              : '${habits.length} habits',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      for (var index = 0; index < habits.length; index++) ...[
                        if (index > 0) const SizedBox(height: 12),
                        _HabitCard(
                          habit: habits[index],
                          controller: controller,
                          onDelete: () => _removeHabit(context, habits[index]),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Habits repeat daily. Keep the list short and focused.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.controller,
    required this.onDelete,
  });

  final Habit habit;
  final HabitController controller;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final streak = controller.currentStreak(habit.id);
    final weeklyDone = controller.completedInLastSevenDays(habit.id);
    final weeklyRate = weeklyDone / 7;
    final streakLabel = streak == 1 ? '1 day streak' : '$streak day streak';

    return Card(
      child: InkWell(
        onTap: () => showHabitEditor(context, controller, habit: habit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PartBadge(
                    part: habit.part,
                    icon: habit.icon,
                    size: 48,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              _MetaItem(
                                icon: habit.part.icon,
                                label: habit.part.label,
                              ),
                              _MetaItem(
                                icon: Icons.local_fire_department_rounded,
                                label:
                                    streak > 0 ? streakLabel : 'No streak yet',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<_HabitMenuAction>(
                    tooltip: 'Habit options',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (action) {
                      switch (action) {
                        case _HabitMenuAction.edit:
                          showHabitEditor(context, controller, habit: habit);
                        case _HabitMenuAction.delete:
                          onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem<_HabitMenuAction>(
                        value: _HabitMenuAction.edit,
                        child: Row(
                          children: [
                            Icon(Icons.edit_rounded, size: 22),
                            SizedBox(width: 12),
                            Flexible(child: Text('Edit habit')),
                          ],
                        ),
                      ),
                      PopupMenuItem<_HabitMenuAction>(
                        value: _HabitMenuAction.delete,
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 22,
                              color: scheme.error,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                'Delete habit',
                                style: TextStyle(color: scheme.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: weeklyRate,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                          color: weeklyDone == 7
                              ? palette.success
                              : scheme.primary,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$weeklyDone of 7 days',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
