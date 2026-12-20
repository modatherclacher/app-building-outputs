import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/page_body_sliver.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime selected = store.selectedDate;
    final bool isToday = store.isSelectedToday;
    final List<Habit> habits = store.habitsForDay(selected);
    final int total = habits.length;
    final int completed = store.countCompleted(habits, selected);
    final bool allDone = total > 0 && completed == total;

    final String subtitle;
    if (!isToday) {
      subtitle = 'You are checking in for an earlier day.';
    } else if (total == 0) {
      subtitle = 'A fresh day. Add a first habit to begin.';
    } else if (allDone) {
      subtitle = 'Everything is checked off. Well done.';
    } else if (completed == 0) {
      subtitle = 'A fresh day. Check off one habit to begin.';
    } else {
      subtitle =
          'You have checked in $completed of $total. Keep going at your pace.';
    }

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Today'),
          actions: <Widget>[
            if (!isToday)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: 'Back to today',
                  onPressed: store.goToToday,
                  icon: const Icon(Icons.today_rounded),
                ),
              ),
          ],
        ),
        PageBodySliver(
          children: <Widget>[
            Text(
              fullDateLabel(selected),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _WeekStrip(store: store),
            const SizedBox(height: 24),
            _TodayProgressCard(
              completed: completed,
              total: total,
              allDone: allDone,
              isToday: isToday,
            ),
            const SizedBox(height: 24),
            if (store.habits.isEmpty)
              EmptyState(
                icon: Icons.checklist_rounded,
                title: 'Start with one small habit',
                message:
                    'Your daily checklist will live here. Add a habit you can repeat in a couple of minutes.',
                actionLabel: 'Create a habit',
                onAction: () => showHabitEditorSheet(context, store),
              )
            else if (habits.isEmpty)
              EmptyState(
                icon: Icons.event_available_rounded,
                title: 'Nothing scheduled for this day',
                message:
                    'These habits had not started yet. Head back to today to see your current checklist.',
                actionLabel: 'Back to today',
                actionIcon: Icons.today_rounded,
                onAction: store.goToToday,
              )
            else ...<Widget>[
              _ChecklistHeader(
                count: total,
                onAdd: () => showHabitEditorSheet(context, store),
              ),
              const SizedBox(height: 12),
              for (int index = 0; index < habits.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: index == habits.length - 1 ? 0 : 12,
                  ),
                  child: HabitChecklistTile(
                    habit: habits[index],
                    date: selected,
                    today: store.today,
                    onToggle: () {
                      HapticFeedback.selectionClick();
                      store.toggleHabit(habits[index].id, selected);
                    },
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  tooltip: 'Previous week',
                  onPressed: store.showPreviousWeek,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    monthYearLabel(store.selectedDate),
                    style: theme.textTheme.labelLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  tooltip: 'Next week',
                  onPressed: store.canShowNextWeek ? store.showNextWeek : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: <Widget>[
                for (final DateTime day in store.visibleWeekDays)
                  Expanded(
                    child: _DayCell(day: day, store: store),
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
  const _DayCell({required this.day, required this.store});

  final DateTime day;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool selected = isSameDay(day, store.selectedDate);
    final bool isToday = isSameDay(day, store.today);
    final bool enabled = !day.isAfter(store.today);
    final Color faded = scheme.onSurface.withValues(alpha: 0.38);
    final VoidCallback? onTap = enabled
        ? () {
            HapticFeedback.selectionClick();
            store.selectDate(day);
          }
        : null;

    final String label = '${weekdayName(day)}, ${monthName(day)} ${day.day}'
        '${isToday ? ', today' : ''}${selected ? ', selected' : ''}';

    return Semantics(
      label: label,
      button: true,
      enabled: enabled,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: <Widget>[
              Text(
                weekdayInitial(day),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected
                      ? scheme.primary
                      : enabled
                          ? scheme.onSurfaceVariant
                          : faded,
                  fontWeight:
                      selected || isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primary
                      : isToday
                          ? scheme.primaryContainer
                          : Colors.transparent,
                  shape: BoxShape.circle,
                  border: isToday && !selected
                      ? Border.all(color: scheme.primary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${day.day}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? scheme.onPrimary
                        : isToday
                            ? scheme.onPrimaryContainer
                            : enabled
                                ? scheme.onSurface
                                : faded,
                    fontWeight: FontWeight.w700,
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

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.completed,
    required this.total,
    required this.allDone,
    required this.isToday,
  });

  final int completed;
  final int total;
  final bool allDone;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitColors habitColors = context.habitColors;
    final double rate = total == 0 ? 0 : completed / total;
    final int percent = (rate * 100).round();
    final Color activeColor = allDone ? habitColors.success : scheme.primary;

    final String title = allDone
        ? 'All done'
        : isToday
            ? "Today's progress"
            : 'Progress that day';

    final String message;
    if (total == 0) {
      message = 'Add a habit to start your checklist.';
    } else if (allDone) {
      message = isToday
          ? 'Every habit is checked off for today.'
          : 'Every habit is checked off for this day.';
    } else if (completed == 0) {
      message = 'Nothing checked off yet. Start with the easiest one.';
    } else if (total - completed == 1) {
      message = '$completed of $total complete. One more to go.';
    } else {
      message = '$completed of $total complete. ${total - completed} to go.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            ProgressRing(
              progress: rate,
              size: 72,
              strokeWidth: 8,
              color: activeColor,
              semanticLabel:
                  'Progress: $completed of $total habits complete, $percent percent',
              center: Padding(
                padding: const EdgeInsets.all(12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$completed/$total',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (allDone)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: habitColors.success,
                          ),
                        ),
                      Flexible(
                        child: Text(title, style: theme.textTheme.titleMedium),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: rate,
                        minHeight: 8,
                        color: activeColor,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$percent% complete',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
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

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.count, required this.onAdd});

  final int count;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Daily checklist',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              habitCountLabel(count),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        FilledButton.icon(
          key: const Key('today-add-habit'),
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New habit'),
        ),
      ],
    );
  }
}
