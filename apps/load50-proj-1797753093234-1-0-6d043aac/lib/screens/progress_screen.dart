import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_visuals.dart';

Future<void> showWeeklyGoalDialog(BuildContext context, HabitStore store) async {
  var selected = store.weeklyGoal;
  final result = await showDialog<int>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          return AlertDialog(
            icon: Icon(Icons.flag_rounded, color: scheme.primary),
            title: const Text('Weekly goal'),
            scrollable: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aim to complete this share of your scheduled check-ins over the last seven days.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [60, 70, 80, 90, 100].map((value) {
                    return ChoiceChip(
                      label: Text('$value%'),
                      selected: selected == value,
                      onSelected: (_) => setDialogState(() => selected = value),
                    );
                  }).toList(growable: false),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, selected),
                child: const Text('Save goal'),
              ),
            ],
          );
        },
      );
    },
  );
  if (result != null) {
    store.setWeeklyGoal(result);
    HapticFeedback.selectionClick();
  }
}

class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditGoal,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final VoidCallback onEditGoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        key: const PageStorageKey<String>('progress-scroll'),
        slivers: [
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your last 7 days',
                    style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'A clear view of the rhythm you are building.',
                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 20),
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Your progress will bloom here',
                    message:
                        'Add your first habit and start checking off days. Your weekly rhythm will show up here.',
                    actionLabel: 'Create a habit',
                    onAction: onAddHabit,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final stats = store.lastDays(7);
    final weekCompleted = stats.fold<int>(0, (sum, stat) => sum + stat.completed);
    final weekScheduled = stats.fold<int>(0, (sum, stat) => sum + stat.scheduled);
    final weekRate = weekScheduled == 0 ? 0.0 : weekCompleted / weekScheduled;
    final goal = store.weeklyGoal;
    final goalMet = weekScheduled > 0 && weekRate * 100 >= goal - 0.0001;
    final best = store.bestStreakOverall();
    final daysWon = store.daysWonInLast(30);
    final habitsToday = store.habitsForDay(store.today).length;

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Your last 7 days',
                style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                'A clear view of the rhythm you are building.',
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              _WeeklyGoalCard(
                weekRate: weekRate,
                weekCompleted: weekCompleted,
                weekScheduled: weekScheduled,
                goal: goal,
                goalMet: goalMet,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onEditGoal,
                  icon: const Icon(Icons.flag_rounded),
                  label: Text('Weekly goal: $goal%'),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Seven-day rhythm',
                style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 12),
              _WeekBarChart(stats: stats, today: store.today),
              const SizedBox(height: 24),
              Text(
                'At a glance',
                style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 12),
              _StatsGrid(
                bestDays: best?.days ?? 0,
                bestCaption: best?.habit.name ?? 'Start one today',
                totalCheckIns: store.totalCheckIns,
                activeHabits: habits.length,
                habitsToday: habitsToday,
                daysWon: daysWon,
              ),
              const SizedBox(height: 24),
              Text(
                'Habit consistency',
                style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                'Check-ins over the last 30 days.',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              ...habits.map((habit) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ConsistencyCard(
                    habit: habit,
                    consistency: store.consistencyFor(habit, days: 30),
                  ),
                );
              }),
            ]),
          ),
        ),
      ],
    );
  }
}

class _WeeklyGoalCard extends StatelessWidget {
  const _WeeklyGoalCard({
    required this.weekRate,
    required this.weekCompleted,
    required this.weekScheduled,
    required this.goal,
    required this.goalMet,
  });

  final double weekRate;
  final int weekCompleted;
  final int weekScheduled;
  final int goal;
  final bool goalMet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (weekRate * 100).round();
    final gap = (goal - weekRate * 100).ceil().clamp(0, 100).toInt();
    final String message;
    if (goalMet) {
      message = 'You hit your weekly target. Keep the rhythm steady.';
    } else if (weekScheduled == 0) {
      message = 'No scheduled check-ins in the last seven days.';
    } else {
      message = '$weekCompleted of $weekScheduled check-ins done. $gap ${gap == 1 ? 'point' : 'points'} to go.';
    }
    final barValue = goal <= 0 ? 0.0 : (weekRate / (goal / 100)).clamp(0.0, 1.0).toDouble();
    final badgeBackground =
        goalMet ? AppTheme.successContainer(context) : scheme.secondaryContainer;
    final badgeForeground =
        goalMet ? AppTheme.onSuccessContainer(context) : scheme.onSecondaryContainer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Weekly goal',
                    style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        goalMet ? Icons.check_circle_rounded : Icons.trending_up_rounded,
                        size: 16,
                        color: badgeForeground,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        goalMet ? 'Goal met' : 'In progress',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: badgeForeground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              runSpacing: 0,
              children: [
                Text(
                  '$percent%',
                  style: theme.textTheme.displaySmall?.copyWith(color: scheme.onSurface),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'of $goal% goal',
                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Semantics(
              label: goalMet ? 'Weekly goal met' : 'Weekly goal progress',
              value: '$percent percent of $goal percent goal',
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: barValue,
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: goalMet ? AppTheme.success(context) : scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekBarChart extends StatelessWidget {
  const _WeekBarChart({required this.stats, required this.today});

  final List<DayStat> stats;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final todayDate = dateOnly(today);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart_rounded, size: 20, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Completed vs scheduled',
                    style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 168,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: stats.map((stat) {
                  return Expanded(
                    child: _BarColumn(
                      stat: stat,
                      isToday: dateOnly(stat.date) == todayDate,
                    ),
                  );
                }).toList(growable: false),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _LegendItem(color: scheme.primary, label: 'Completed'),
                _LegendItem(
                  color: scheme.surfaceContainerHighest,
                  borderColor: scheme.outlineVariant,
                  label: 'Scheduled',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({required this.stat, required this.isToday});

  final DayStat stat;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final weekdayName = weekdayFullNames[stat.date.weekday - 1];
    final semantics = stat.scheduled == 0
        ? '${isToday ? 'Today, ' : ''}$weekdayName: rest day'
        : '${isToday ? 'Today, ' : ''}$weekdayName: ${stat.completed} of ${stat.scheduled} completed';

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: Alignment.bottomCenter,
                child: Semantics(
                  label: semantics,
                  child: ExcludeSemantics(
                    child: Container(
                      width: 24,
                      height: constraints.maxHeight,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: stat.ratio.clamp(0.0, 1.0).toDouble()),
                        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 650),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          if (stat.scheduled == 0 || value <= 0) {
                            return const SizedBox(width: double.infinity, height: 0);
                          }
                          return FractionallySizedBox(
                            heightFactor: value,
                            widthFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(100),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isToday ? scheme.primary : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Text(
            weekdaySingleLetters[stat.date.weekday] ?? '',
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.onPrimary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.borderColor,
  });

  final Color color;
  final String label;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: borderColor == null ? null : Border.all(color: borderColor!),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.bestDays,
    required this.bestCaption,
    required this.totalCheckIns,
    required this.activeHabits,
    required this.habitsToday,
    required this.daysWon,
  });

  final int bestDays;
  final String bestCaption;
  final int totalCheckIns;
  final int activeHabits;
  final int habitsToday;
  final int daysWon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  iconBackground: scheme.tertiaryContainer,
                  iconForeground: scheme.onTertiaryContainer,
                  value: '$bestDays',
                  unit: bestDays == 1 ? 'day' : 'days',
                  label: 'Best streak',
                  caption: bestCaption,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.task_alt_rounded,
                  iconBackground: scheme.secondaryContainer,
                  iconForeground: scheme.onSecondaryContainer,
                  value: '$totalCheckIns',
                  unit: 'total',
                  label: 'Check-ins',
                  caption: 'All time',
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
                child: _StatCard(
                  icon: Icons.checklist_rounded,
                  iconBackground: scheme.primaryContainer,
                  iconForeground: scheme.onPrimaryContainer,
                  value: '$activeHabits',
                  unit: activeHabits == 1 ? 'habit' : 'habits',
                  label: 'Active habits',
                  caption: '$habitsToday on today\'s list',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.emoji_events_rounded,
                  iconBackground: AppTheme.successContainer(context),
                  iconForeground: AppTheme.onSuccessContainer(context),
                  value: '$daysWon',
                  unit: 'of 30',
                  label: 'Days won',
                  caption: 'Last 30 days',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconBackground,
    required this.iconForeground,
    required this.value,
    required this.unit,
    required this.label,
    required this.caption,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final String value;
  final String unit;
  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: iconForeground),
            ),
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 4,
              runSpacing: 0,
              children: [
                Text(
                  value,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    unit,
                    style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.habit, required this.consistency});

  final Habit habit;
  final HabitConsistency consistency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (consistency.ratio * 100).round();
    final summary = consistency.scheduled == 0
        ? 'No scheduled days yet'
        : '${consistency.completed} of ${consistency.scheduled} check-ins';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                HabitIconTile(
                  iconKey: habit.iconKey,
                  colorIndex: habit.colorIndex,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${scheduleLabel(habit.weekdays)} · $summary',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$percent%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              label: '${habit.name} consistency',
              value: '$percent percent',
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: consistency.ratio.clamp(0.0, 1.0).toDouble(),
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
