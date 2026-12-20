import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.habit,
    required this.today,
  });

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = dateOnly(today);
    final days = <DateTime>[
      for (var i = 6; i >= 0; i--) addDays(base, -i),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < days.length; i++)
          Padding(
            padding: EdgeInsets.only(right: i == days.length - 1 ? 0 : 7),
            child: Semantics(
              label:
                  '${weekdayShort(days[i])}, ${habit.isDoneOn(days[i]) ? 'done' : 'not done'}',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    weekdayInitial(days[i]),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: days[i] == base
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight:
                          days[i] == base ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: habit.isDoneOn(days[i])
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      border: Border.all(
                        color: habit.isDoneOn(days[i])
                            ? scheme.primary
                            : scheme.outlineVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
