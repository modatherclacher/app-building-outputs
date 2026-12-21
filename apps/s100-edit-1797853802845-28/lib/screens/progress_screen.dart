import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar(
              title: Text('Progress'),
              pinned: true,
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Your progress starts here',
                  message:
                      'Add a habit and check it off for a few days. Your 28-day view will grow with you.',
                  action: FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Small steps, seen over time',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: _StatCard(
                                icon: Icons.local_fire_department_outlined,
                                label: 'Best current streak',
                                value: _daysLabel(store.bestCurrentStreak),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.event_available_outlined,
                                label: 'Check-ins in 28 days',
                                value: '${store.checkInsInLast28Days}',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _RhythmCard(store: store),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: onAddHabit,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add a habit'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  static String _daysLabel(int days) {
    if (days == 0) {
      return '0 days';
    }
    return days == 1 ? '1 day' : '$days days';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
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
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 22, color: scheme.primary),
            const SizedBox(height: 10),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = store.today;
    final DateTime start = today.subtract(const Duration(days: 27));
    final List<DateTime> days = List<DateTime>.generate(
      28,
      (int index) => today.subtract(Duration(days: 27 - index)),
    );
    final int percent = (store.completionRateInLast28Days * 100).round();

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '28-day rhythm',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatShortDate(start)} to ${formatShortDate(today)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$percent%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                const double gap = 6;
                final double cellWidth = (constraints.maxWidth - gap * 6) / 7;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: days.map((DateTime day) {
                    final int done = store.completedCountOn(day);
                    final int total = store.habits.length;
                    final bool isToday = dateKey(day) == dateKey(today);
                    return SizedBox(
                      width: cellWidth,
                      child: _DayCell(
                        day: day,
                        done: done,
                        total: total,
                        isToday: isToday,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: <Widget>[
                _LegendItem(
                  background: scheme.primary,
                  foreground: scheme.onPrimary,
                  icon: Icons.check_rounded,
                  label: 'All done',
                ),
                _LegendItem(
                  background: scheme.secondaryContainer,
                  foreground: scheme.onSecondaryContainer,
                  icon: Icons.horizontal_rule_rounded,
                  label: 'Some done',
                ),
                _LegendItem(
                  background: scheme.surfaceContainerHighest,
                  foreground: scheme.onSurfaceVariant,
                  icon: Icons.circle_outlined,
                  label: 'None',
                ),
                _LegendItem(
                  background: scheme.surfaceContainerHighest,
                  foreground: scheme.onSurfaceVariant,
                  icon: Icons.today_outlined,
                  label: 'Today',
                  border: Border.all(color: scheme.tertiary, width: 2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double fraction = total == 0 ? 0 : done / total;

    late final Color background;
    late final Color foreground;
    late final IconData icon;
    if (fraction >= 1) {
      background = scheme.primary;
      foreground = scheme.onPrimary;
      icon = Icons.check_rounded;
    } else if (fraction > 0) {
      background = scheme.secondaryContainer;
      foreground = scheme.onSecondaryContainer;
      icon = Icons.horizontal_rule_rounded;
    } else {
      background = scheme.surfaceContainerHighest;
      foreground = scheme.onSurfaceVariant;
      icon = Icons.circle_outlined;
    }

    return Semantics(
      label:
          '${formatLongDate(day)}, $done of $total habits done${isToday ? ', today' : ''}',
      child: ExcludeSemantics(
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border:
                isToday ? Border.all(color: scheme.tertiary, width: 2) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                '${day.day}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Icon(icon, size: 13, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.label,
    this.border,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
  final String label;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(6),
            border: border,
          ),
          child: Icon(icon, size: 13, color: foreground),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
