import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/formatters.dart';

class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Completion by day',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Last 7 days',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 148,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Semantics(
                          label: '${weekdayShort(day.day)}: '
                              '${day.completed} of ${day.total} habits done',
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final ratio =
                                        day.ratio.clamp(0.0, 1.0).toDouble();
                                    return SizedBox.expand(
                                      child: Stack(
                                        alignment: Alignment.bottomCenter,
                                        children: [
                                          Container(
                                            width: 20,
                                            height: constraints.maxHeight,
                                            decoration: BoxDecoration(
                                              color: scheme
                                                  .surfaceContainerHighest,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          TweenAnimationBuilder<double>(
                                            tween: Tween(
                                              begin: 0.0,
                                              end: ratio,
                                            ),
                                            duration: const Duration(
                                              milliseconds: 450,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            builder: (context, value, _) {
                                              return Container(
                                                width: 20,
                                                height: constraints.maxHeight *
                                                    value,
                                                decoration: BoxDecoration(
                                                  color: day.isToday
                                                      ? scheme.primary
                                                      : scheme.secondary,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  day.isToday ? 'Today' : weekdayShort(day.day),
                                  maxLines: 1,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: day.isToday
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                    fontWeight: day.isToday
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
