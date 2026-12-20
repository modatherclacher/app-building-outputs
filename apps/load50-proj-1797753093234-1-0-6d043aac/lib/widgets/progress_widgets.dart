import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.centerLabel,
    required this.semanticsLabel,
    this.size = 96,
  });

  final double value;
  final String centerLabel;
  final String semanticsLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final clamped = value.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: clamped),
                duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 550),
                curve: Curves.easeOutCubic,
                builder: (context, animated, _) {
                  return CircularProgressIndicator(
                    value: animated,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.14),
                    color: scheme.primary,
                  );
                },
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      centerLabel,
                      maxLines: 1,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WeekGlance extends StatelessWidget {
  const WeekGlance({super.key, required this.stats, required this.today});

  final List<DayStat> stats;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final todayDate = dateOnly(today);
    return Row(
      children: stats.map((stat) {
        final isToday = dateOnly(stat.date) == todayDate;
        final weekdayName = weekdayFullNames[stat.date.weekday - 1];
        final semantics = stat.scheduled == 0
            ? '${isToday ? 'Today, ' : ''}$weekdayName: rest day'
            : '${isToday ? 'Today, ' : ''}$weekdayName: ${stat.completed} of ${stat.scheduled} done';
        return Expanded(
          child: Semantics(
            label: semantics,
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: _DayDot(stat: stat),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.only(bottom: 2),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isToday ? scheme.onPrimaryContainer : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      weekdaySingleLetters[stat.date.weekday] ?? '',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: isToday ? 1 : 0.78),
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.stat});

  final DayStat stat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (stat.scheduled == 0) {
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.onPrimaryContainer.withValues(alpha: 0.25), width: 2),
        ),
        child: Icon(
          Icons.remove_rounded,
          size: 16,
          color: scheme.onPrimaryContainer.withValues(alpha: 0.55),
        ),
      );
    }
    if (stat.ratio >= 1) {
      return DecoratedBox(
        decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 17, color: scheme.onPrimary),
      );
    }
    return CircularProgressIndicator(
      value: stat.ratio,
      strokeWidth: 3,
      strokeCap: StrokeCap.round,
      color: scheme.primary,
      backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
    );
  }
}
