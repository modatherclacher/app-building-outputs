import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/progress_widgets.dart';

class TodayView extends StatelessWidget {
  const TodayView({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onShowAbout,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final VoidCallback onShowAbout;

  void _toggle(Habit habit) {
    final today = store.today;
    final wasDone = store.isCompleted(habit.id, today);
    final total = store.habitsForDay(today).length;
    final completedBefore = store.completedCountForDay(today);
    store.toggleCompletion(habit.id);
    final completedAfter = completedBefore + (wasDone ? -1 : 1);
    if (!wasDone && total > 0 && completedAfter == total) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final habits = store.habitsForDay(today);
    final total = habits.length;
    final completed = store.completedCountForDay(today);
    final remaining = total - completed;
    final allDone = total > 0 && remaining == 0;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: [
        SliverAppBar.large(
          title: const Text('Load 1-0'),
          actions: [
            IconButton(
              onPressed: onShowAbout,
              icon: const Icon(Icons.auto_awesome_rounded),
              tooltip: 'About Load 1-0',
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                greeting,
                style: theme.textTheme.headlineMedium?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      formatFullDate(today),
                      style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _TodayHero(store: store, completed: completed, total: total),
              const SizedBox(height: 24),
              if (total == 0)
                EmptyState(
                  icon: store.habits.isEmpty ? Icons.checklist_rounded : Icons.spa_rounded,
                  title: store.habits.isEmpty ? 'Start with one small habit' : 'A quiet day',
                  message: store.habits.isEmpty
                      ? 'Add a habit and it will show up on your daily checklist. Keep it easy enough to repeat tomorrow.'
                      : 'Nothing is scheduled for today. Add a habit or simply enjoy the pause.',
                  actionLabel: store.habits.isEmpty ? 'Create your first habit' : 'Add a habit',
                  onAction: onAddHabit,
                )
              else ...[
                _ChecklistHeader(remaining: remaining, allDone: allDone),
                const SizedBox(height: 12),
                ...habits.map((habit) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitCheckTile(
                      habit: habit,
                      done: store.isCompleted(habit.id, today),
                      streak: store.currentStreak(habit),
                      onToggle: () => _toggle(habit),
                    ),
                  );
                }),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ),
                const SizedBox(height: 20),
                _TodayFooter(allDone: allDone),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.store,
    required this.completed,
    required this.total,
  });

  final HabitStore store;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final remaining = total - completed;
    final ratio = total == 0 ? 0.0 : completed / total;
    final percent = (ratio * 100).round();
    final String message;
    if (total == 0) {
      message = "Add a habit to load today's checklist.";
    } else if (remaining == 0) {
      message = 'Day won. That is a clean 1-0.';
    } else if (remaining == 1) {
      message = 'One tap left to win the day.';
    } else if (completed == 0) {
      message = 'One tap starts the streak.';
    } else {
      message = '$remaining taps left to win the day.';
    }
    final onHero = scheme.onPrimaryContainer;

    return Card(
      color: scheme.primaryContainer,
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -48,
            child: IgnorePointer(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: onHero.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            right: 44,
            bottom: -54,
            child: IgnorePointer(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bolt_rounded, size: 18, color: onHero),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  "TODAY'S LOAD",
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: onHero,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$completed of $total',
                              maxLines: 1,
                              style: theme.textTheme.displaySmall?.copyWith(color: onHero),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            message,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: onHero.withValues(alpha: 0.86),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ProgressRing(
                      value: ratio,
                      centerLabel: '$percent%',
                      semanticsLabel: total == 0
                          ? 'No habits scheduled today'
                          : '$completed of $total habits done, $percent percent',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Divider(color: onHero.withValues(alpha: 0.14), height: 1),
                const SizedBox(height: 14),
                WeekGlance(stats: store.lastDays(7), today: store.today),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.remaining, required this.allDone});

  final int remaining;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final badgeBackground =
        allDone ? AppTheme.successContainer(context) : scheme.secondaryContainer;
    final badgeForeground =
        allDone ? AppTheme.onSuccessContainer(context) : scheme.onSecondaryContainer;
    return Row(
      children: [
        Expanded(
          child: Text(
            'Daily checklist',
            style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: badgeBackground,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (allDone) ...[
                Icon(Icons.check_circle_rounded, size: 16, color: badgeForeground),
                const SizedBox(width: 4),
              ],
              Text(
                allDone ? 'All done' : '$remaining left',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: badgeForeground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayFooter extends StatelessWidget {
  const _TodayFooter({required this.allDone});

  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (allDone) {
      final foreground = AppTheme.onSuccessContainer(context);
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.successContainer(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.emoji_events_rounded, size: 26, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A clean 1-0 for today',
                    style: theme.textTheme.titleMedium?.copyWith(color: foreground),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Every habit is checked off. Come back tomorrow to keep the run going.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.tips_and_updates_rounded, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Steady days beat perfect days.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
