import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final List<DateTime> week = lastDays(7);
        final DateTime today = dateOnly(DateTime.now());

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Insights')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      emoji: '📊',
                      title: 'Nothing to measure yet',
                      message:
                          'Add a habit and check it off to see your weekly rhythm here.',
                      actionLabel: 'Create a habit',
                      onAction: () => showHabitEditor(context, store),
                    )
                  else ...<Widget>[
                    _WeeklyCard(
                      week: week,
                      today: today,
                      habits: habits,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StatTile(
                            icon: Icons.check_circle_outline,
                            label: 'Done today',
                            value: '${store.doneToday} of ${habits.length}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatTile(
                            icon: Icons.local_fire_department_outlined,
                            label: 'Current streak',
                            value: '${store.bestCurrentStreak} days',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StatTile(
                            icon: Icons.emoji_events_outlined,
                            label: 'Best streak',
                            value: '${store.bestEverStreak} days',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatTile(
                            icon: Icons.calendar_today_outlined,
                            label: 'Check-ins',
                            value: '${_totalCheckIns(habits)}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Habit strength', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Completion over the last 30 days.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: <Widget>[
                          for (int index = 0;
                              index < habits.length;
                              index++) ...[
                            if (index > 0)
                              Divider(
                                height: 1,
                                color: scheme.outlineVariant.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            _HabitStrengthRow(habit: habits[index]),
                          ],
                        ],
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

  static int _totalCheckIns(List<Habit> habits) {
    int total = 0;
    for (final Habit habit in habits) {
      total += habit.completedDays.length;
    }
    return total;
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({
    required this.week,
    required this.today,
    required this.habits,
  });

  final List<DateTime> week;
  final DateTime today;
  final List<Habit> habits;

  double _ratio(DateTime day) {
    if (habits.isEmpty) {
      return 0;
    }
    final int done = habits.where((Habit habit) => habit.isDone(day)).length;
    return done / habits.length;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                'Daily completion',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final DateTime day in week)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _DayBar(
                        day: day,
                        ratio: _ratio(day),
                        isToday: day == today,
                      ),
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
  const _DayBar({
    required this.day,
    required this.ratio,
    required this.isToday,
  });

  final DateTime day;
  final double ratio;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Semantics(
      label: '${weekdayShort(day)}: ${(ratio * 100).round()} percent complete',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double maxHeight = constraints.maxHeight;
                final double barHeight =
                    (maxHeight * ratio).clamp(6.0, maxHeight);
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    width: 18,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: isToday
                          ? scheme.primary
                          : scheme.primary.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayLetter(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 22, color: scheme.primary),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitStrengthRow extends StatelessWidget {
  const _HabitStrengthRow({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double rate = habit.completionRate(30);
    final int percent = (rate * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: habit.color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        habit.name,
                        style: theme.textTheme.bodyLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$percent%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: rate,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: habit.color,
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
