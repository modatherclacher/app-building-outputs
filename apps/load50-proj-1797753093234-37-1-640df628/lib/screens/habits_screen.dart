import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/streak_pill.dart';
import '../widgets/weekly_dots.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final habits = controller.habits;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(
              pinned: true,
              title: Text('Habits'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.spa_rounded,
                      title: 'Nothing to tend yet',
                      message:
                          'Choose one small habit. You can always add more later.',
                      actionLabel: 'New habit',
                      onAction: () => showHabitEditor(context, controller),
                    )
                  else ...<Widget>[
                    Text(
                      'Your rituals',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${habits.length} ${habits.length == 1 ? "habit" : "habits"} in your daily rhythm.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showHabitEditor(context, controller),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitManagementCard(
                          controller: controller,
                          habit: habit,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

enum _HabitMenuAction { edit, delete }

class _HabitManagementCard extends StatelessWidget {
  const _HabitManagementCard({
    required this.controller,
    required this.habit,
  });

  final HabitController controller;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = Color.alphaBlend(
      habit.color.withValues(alpha: 0.16),
      scheme.surfaceContainerLow,
    );
    final weekCount = controller.completedInLastSevenDays(habit);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showHabitEditor(context, controller, habit: habit),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 23),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (habit.cue.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 3),
                          Text(
                            habit.cue,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton<_HabitMenuAction>(
                    tooltip: 'Habit options',
                    onSelected: (action) {
                      if (action == _HabitMenuAction.edit) {
                        showHabitEditor(context, controller, habit: habit);
                      } else {
                        _confirmDelete(context, controller, habit);
                      }
                    },
                    itemBuilder: (context) {
                      return <PopupMenuEntry<_HabitMenuAction>>[
                        const PopupMenuItem<_HabitMenuAction>(
                          value: _HabitMenuAction.edit,
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.edit_outlined),
                              SizedBox(width: 12),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem<_HabitMenuAction>(
                          value: _HabitMenuAction.delete,
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.delete_outline_rounded,
                                color: scheme.error,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Delete',
                                style: TextStyle(color: scheme.error),
                              ),
                            ],
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  StreakPill(days: controller.currentStreak(habit)),
                  Text(
                    '$weekCount of 7 this week',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              WeeklyDots(
                controller: controller,
                habit: habit,
                showLabels: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  HabitController controller,
  Habit habit,
) async {
  final scheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: const Text('Delete habit?'),
        content: Text(
          'This removes "${habit.name}" and its check-in history.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  if (confirmed != true || !context.mounted) return;

  controller.deleteHabit(habit.id);
  HapticFeedback.mediumImpact();
  final messenger = ScaffoldMessenger.of(context);
  messenger.removeCurrentSnackBar();
  messenger.showSnackBar(
    const SnackBar(content: Text('Habit deleted')),
  );
}
