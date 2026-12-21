import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Habit> habits = store.habits;
    final DateTime today = store.today;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        Text(
          formatLongDate(today),
          style: textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          CalmEmptyState(
            icon: Icons.checklist_rounded,
            title: 'A fresh page',
            message:
                'Add your first habit and start a calm daily routine.',
            actionLabel: 'Add your first habit',
            onAction: () => showAddHabitSheet(context),
          )
        else ...<Widget>[
          _TodayProgressCard(store: store),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: store.allDoneToday
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    store.completeAllToday();
                  },
            icon: Icon(
              store.allDoneToday
                  ? Icons.done_all_rounded
                  : Icons.task_alt_rounded,
            ),
            label: Text(
              store.allDoneToday
                  ? 'All done for today'
                  : 'Complete all',
            ),
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily checklist',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${store.completedToday} of ${store.totalToday} done',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final Habit habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HabitTile(
                habit: habit,
                done: habit.isDoneOn(today),
                streak: habit.streak(today),
                onToggle: () {
                  HapticFeedback.selectionClick();
                  store.toggleHabit(habit.id);
                },
              ),
            ),
        ],
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.store});

  final HabitStore store;

  String get _message {
    final double progress = store.todayProgress;
    if (progress <= 0) {
      return 'A fresh start. Pick one habit to begin.';
    }
    if (progress < 0.5) {
      return 'Nice start. Keep the momentum gentle.';
    }
    if (progress < 1) {
      return 'Halfway there. You are doing great.';
    }
    return 'Everything checked. Enjoy the rest of your day.';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double progress = store.todayProgress;
    final int percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "Today's progress",
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${store.completedToday} of ${store.totalToday} habits complete',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.onPrimaryContainer.withValues(
                        alpha: 0.14,
                      ),
                      color: scheme.primary,
                    ),
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            '$percent%',
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _message,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
