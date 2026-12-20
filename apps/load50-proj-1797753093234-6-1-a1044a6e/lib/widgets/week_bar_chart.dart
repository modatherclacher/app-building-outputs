import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/dates.dart';

class WeekBarChart extends StatelessWidget {
  const WeekBarChart({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final labelSpace = MediaQuery.textScalerOf(context).scale(46) + 8;
    return SizedBox(
      height: labelSpace + 104,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < days.length; index++) ...[
            if (index > 0) const SizedBox(width: 6),
            Expanded(
              child: _DayBar(
                summary: days[index],
                isToday: index == days.length - 1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.summary, required this.isToday});

  final DaySummary summary;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelColor = isToday ? scheme.primary : scheme.onSurfaceVariant;
    final semantics = summary.isRestDay
        ? '${weekdayFullName(summary.date)}, ${shortDateLabel(summary.date)}: rest day'
        : '${weekdayFullName(summary.date)}, ${shortDateLabel(summary.date)}: ${summary.completed} of ${summary.scheduled} habits done';
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 22,
                    height: constraints.maxHeight,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(11),
                      border: isToday
                          ? Border.all(
                              color: scheme.primary.withValues(alpha: 0.45),
                            )
                          : null,
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          end: summary.isRestDay ? 0 : summary.ratio,
                        ),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return FractionallySizedBox(
                            heightFactor: value,
                            child: Container(
                              decoration: BoxDecoration(
                                color: summary.isComplete
                                    ? scheme.primary
                                    : scheme.primary.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayInitial(summary.date),
            style: theme.textTheme.labelMedium?.copyWith(
              color: labelColor,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${summary.date.day}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: labelColor,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
