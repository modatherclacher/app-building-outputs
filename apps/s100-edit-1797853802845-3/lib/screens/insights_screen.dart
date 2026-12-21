import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/formatting.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_visuals.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;
        final today = store.today;

        if (habits.isEmpty) {
          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                pinned: true,
                backgroundColor: scheme.surface,
                surfaceTintColor: Colors.transparent,
                scrolledUnderElevation: 0,
                title: const Text('Insights'),
              ),
              SliverToBoxAdapter(
                child: AppEmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Nothing to show yet',
                  message:
                      'Add a habit and check it off. Your weekly rhythm and streaks will appear here.',
                  actionLabel: 'Add habit',
                  onAction: () => showHabitEditor(context, store),
                ),
              ),
            ],
          );
        }

        final days = store.lastSevenDays();
        final weekTotal = store.checkInsThisWeek;
        final best = store.bestStreak;
        final semantic = HabitSemanticColors.of(context);

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              pinned: true,
              backgroundColor: scheme.surface,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              title: const Text('Insights'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _WeeklyChartCard(days: days, totalCheckIns: weekTotal),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.local_fire_department_rounded,
                            iconColor: semantic.streak,
                            label: 'Best streak',
                            value: '$best',
                            supporting: 'day${best == 1 ? '' : 's'} in a row',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.task_alt_rounded,
                            iconColor: scheme.primary,
                            label: 'This week',
                            value: '$weekTotal',
                            supporting: 'check-ins',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Habits this week',
                    trailing: const CountPill(label: 'Last 7 days'),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < habits.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _WeeklyHabitCard(habit: habits[i], today: today),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.days, required this.totalCheckIns});

  final List<DayProgress> days;
  final int totalCheckIns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: surfaceCardDecoration(scheme, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last 7 days',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalCheckIns check-in${totalCheckIns == 1 ? '' : 's'} completed',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.bar_chart_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 156,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: _DayBar(
                      day: days[i],
                      isToday: i == days.length - 1,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = day.fraction.clamp(0.0, 1.0);
    final barColor = isToday
        ? scheme.primary
        : Color.lerp(scheme.primary, scheme.surfaceContainerLow, 0.45)!;

    return Semantics(
      label:
          '${weekdayLong(day.date)}: ${day.completed} of ${day.total} habits',
      excludeSemantics: true,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  width: 18,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: fraction),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return FractionallySizedBox(
                      heightFactor: value,
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 18,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayShort(day.date),
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.supporting,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String supporting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      container: true,
      label: '$label: $value $supporting',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: surfaceCardDecoration(scheme),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              supporting,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyHabitCard extends StatelessWidget {
  const _WeeklyHabitCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  static const int _days = 7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = habit.completionsInLastDays(today, _days);
    final fraction = count / _days;

    return Semantics(
      container: true,
      label: '${habit.name}: completed $count of $_days days this week',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: surfaceCardDecoration(scheme),
        child: Row(
          children: [
            CategoryBadge(category: habit.category),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$count of $_days days',
                    style: theme.textTheme.labelMedium?.copyWith(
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
    );
  }
}
