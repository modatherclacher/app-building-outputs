import 'package:flutter/material.dart';

import '../utils/dates.dart';

class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.days, required this.values});

  final List<DateTime> days;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();

    return SizedBox(
      height: 164,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _ChartBar(
                  day: days[i],
                  value: i < values.length ? values[i] : 0,
                  isToday: _sameDay(days[i], today),
                  theme: theme,
                  scheme: scheme,
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.day,
    required this.value,
    required this.isToday,
    required this.theme,
    required this.scheme,
  });

  final DateTime day;
  final double value;
  final bool isToday;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final double safeValue = value.clamp(0.0, 1.0).toDouble();
    final int percent = (safeValue * 100).round();
    final Color barColor = safeValue == 0
        ? scheme.surfaceContainerHighest
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.4);

    return Semantics(
      label: '${weekdayLong(day)}, $percent percent complete',
      child: Column(
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double available = constraints.maxHeight - 8;
                final double height = available * safeValue;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    height: height < 6 ? 6 : height,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayNarrow(day),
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
