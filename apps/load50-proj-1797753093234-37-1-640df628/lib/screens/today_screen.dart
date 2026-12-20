import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/day_utils.dart';
import '../state/habit_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final habits = controller.habits;

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              pinned: true,
              title: const Text('Today'),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  IconButton(
                    onPressed: () => showHabitEditor(context, controller),
                    tooltip: 'Add habit',
                    icon: const Icon(Icons.add_rounded),
                  ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  const _BrandLine(),
                  const SizedBox(height: 4),
                  Text(
                    friendlyDate(controller.today),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'A clear day',
                      message:
                          'Add your first habit and build a gentle daily rhythm.',
                      actionLabel: 'New habit',
                      onAction: () => showHabitEditor(context, controller),
                    )
                  else ...<Widget>[
                    _TodayProgressCard(controller: controller),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${controller.completedToday} of ${controller.totalHabits}',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitTile(
                          habit: habit,
                          completed: controller.isCompleted(habit),
                          streak: controller.currentStreak(habit),
                          onToggle: () => controller.toggle(habit),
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

class _BrandLine extends StatelessWidget {
  const _BrandLine();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'LOAD 37-1',
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = controller.allDoneToday;
    final percentage = (controller.todayRate * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ProgressRing(
                value: controller.todayRate,
                size: 92,
                strokeWidth: 10,
                color: allDone ? context.habitColors.success : scheme.primary,
                trackColor: scheme.surfaceContainerHighest,
                child: Text(
                  '$percentage%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      allDone ? 'Day complete' : 'Keep the rhythm',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${controller.completedToday} of ${controller.totalHabits} habits checked in',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (allDone) ...<Widget>[
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: context.habitColors.success,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Everything is done for today',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: context.habitColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: allDone
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    controller.checkInAll();
                  },
            icon: Icon(
              allDone ? Icons.check_circle_rounded : Icons.done_all_rounded,
            ),
            label: Text(allDone ? 'All done' : 'Check all'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showHabitEditor(context, controller),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add habit'),
          ),
        ],
      ),
    );
  }
}
