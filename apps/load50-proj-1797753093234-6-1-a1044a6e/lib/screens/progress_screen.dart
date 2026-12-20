import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/stat_card.dart';
import '../widgets/week_bar_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final habits = store.habits;
        final today = store.today;
        final week = store.recentDays(7);
        final weekScheduled = week.fold<int>(
          0,
          (sum, day) => sum + day.scheduled,
        );
        final weekCompleted = week.fold<int>(
          0,
          (sum, day) => sum + day.completed,
        );
        final weekRate =
            weekScheduled == 0 ? 0.0 : weekCompleted / weekScheduled;
        final todaySummary = week.last;
        final allDoneToday = todaySummary.isComplete;
        final canFinish = !todaySummary.isRestDay && !allDoneToday;
        var bestStreak = 0;
        String? bestHabitName;
        for (final habit in habits) {
          final streak = store.longestStreakFor(habit);
          if (streak > bestStreak) {
            bestStreak = streak;
            bestHabitName = habit.name;
          }
        }
        final perfectDays = store.perfectDays();
        final hasHabits = habits.isNotEmpty;

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Progress'),
              actions: [
                if (hasHabits)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: canFinish
                          ? () {
                              HapticFeedback.mediumImpact();
                              final added = store.completeAllToday();
                              final message = added == 1
                                  ? '1 habit checked off. Today is complete.'
                                  : '$added habits checked off. Today is complete.';
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(message)),
                              );
                            }
                          : null,
                      icon: Icon(
                        allDoneToday
                            ? Icons.done_all_rounded
                            : Icons.task_alt_rounded,
                      ),
                      label: Text(
                        allDoneToday
                            ? 'All done'
                            : todaySummary.isRestDay
                                ? 'Rest day'
                                : 'Finish day',
                      ),
                    ),
                  ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: [
                  if (!hasHabits)
                    CalmEmptyState(
                      icon: Icons.insights_rounded,
                      title: 'No progress yet',
                      message:
                          'Add a habit and check it off to see your streak and weekly rhythm grow.',
                      action: FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          showHabitEditor(context, store);
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create a habit'),
                      ),
                    )
                  else ...[
                    _WeeklyOverviewCard(
                      week: week,
                      weekCompleted: weekCompleted,
                      weekScheduled: weekScheduled,
                      weekRate: weekRate,
                    ),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.event_available_rounded,
                              value: '$weekCompleted',
                              label: 'Check-ins',
                              caption: 'Last 7 days',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icon: Icons.local_fire_department_rounded,
                              value: '$bestStreak',
                              label: 'Best streak',
                              caption: bestStreak == 0 || bestHabitName == null
                                  ? 'No streak yet'
                                  : '${bestStreak == 1 ? 'day' : 'days'} · $bestHabitName',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.auto_awesome_rounded,
                              value: '$perfectDays',
                              label: 'Perfect days',
                              caption: 'Last 30 days',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icon: Icons.today_rounded,
                              value:
                                  '${todaySummary.completed} / ${todaySummary.scheduled}',
                              label: 'Today',
                              caption: todaySummary.isRestDay
                                  ? 'Rest day'
                                  : allDoneToday
                                      ? 'Checklist complete'
                                      : '${todaySummary.remaining} ${todaySummary.remaining == 1 ? 'habit' : 'habits'} left',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Last 7 days', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    for (var index = week.length - 1; index >= 0; index--)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _DayHistoryRow(
                          summary: week[index],
                          label: _dayLabel(week[index].date, today),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Center(
                      child: TextButton.icon(
                        onPressed: onOpenToday,
                        icon: const Icon(Icons.checklist_rounded),
                        label: const Text("Open today's checklist"),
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

String _dayLabel(DateTime date, DateTime today) {
  final day = dateOnly(date);
  if (day == today) return 'Today';
  if (day == addDays(today, -1)) return 'Yesterday';
  return weekdayShortName(day);
}

class _WeeklyOverviewCard extends StatelessWidget {
  const _WeeklyOverviewCard({
    required this.week,
    required this.weekCompleted,
    required this.weekScheduled,
    required this.weekRate,
  });

  final List<DaySummary> week;
  final int weekCompleted;
  final int weekScheduled;
  final double weekRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (weekRate * 100).round();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('This week', style: theme.textTheme.titleLarge),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$weekCompleted of $weekScheduled',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '$percent%',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  height: 1.0,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'completion rate',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            weekScheduled == 0
                ? 'No check-ins scheduled in the last 7 days.'
                : '$weekCompleted of $weekScheduled check-ins complete over the last 7 days.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          WeekBarChart(days: week),
        ],
      ),
    );
  }
}

class _DayHistoryRow extends StatelessWidget {
  const _DayHistoryRow({required this.summary, required this.label});

  final DaySummary summary;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = summary.isRestDay
        ? '$label, ${shortDateLabel(summary.date)}: rest day'
        : '$label, ${shortDateLabel(summary.date)}: ${summary.completed} of ${summary.scheduled} habits done';
    return Semantics(
      container: true,
      label: semantics,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 58),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shortDateLabel(summary.date),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: summary.ratio,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: summary.isComplete
                      ? scheme.primary
                      : scheme.primary.withValues(alpha: 0.55),
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (summary.isRestDay)
              Text(
                'Rest',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (summary.isComplete) ...[
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    '${summary.completed}/${summary.scheduled}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: summary.isComplete
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
