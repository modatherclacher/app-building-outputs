import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../utils/date_helpers.dart';
import '../widgets/day_part_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayView extends StatefulWidget {
  const TodayView({super.key, required this.controller});

  final HabitController controller;

  @override
  State<TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<TodayView> {
  late DateTime _windowEnd;

  HabitController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _windowEnd = _controller.today;
  }

  void _openAddHabit() {
    showHabitEditor(context, _controller);
  }

  void _goToToday() {
    final today = _controller.today;
    setState(() => _windowEnd = today);
    _controller.selectToday();
    HapticFeedback.selectionClick();
  }

  void _shiftWindow(int days) {
    final today = _controller.today;
    var next = addDays(_windowEnd, days);
    if (next.isAfter(today)) {
      next = today;
    }
    setState(() => _windowEnd = next);
    _controller.selectDate(next);
    HapticFeedback.selectionClick();
  }

  List<Widget> _buildChecklistSlivers(
    BuildContext context,
    DateTime selectedDate,
  ) {
    final slivers = <Widget>[];
    for (final part in DayPart.values) {
      final partHabits = _controller.habitsForPart(part);
      if (partHabits.isEmpty) {
        continue;
      }
      final doneCount = partHabits
          .where((habit) => _controller.isCompleted(habit.id, selectedDate))
          .length;

      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          sliver: SliverToBoxAdapter(
            child: DayPartHeader(
              part: part,
              countLabel: '$doneCount of ${partHabits.length} done',
            ),
          ),
        ),
      );
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                for (var index = 0; index < partHabits.length; index++) ...[
                  if (index > 0) const SizedBox(height: 8),
                  HabitTile(
                    habit: partHabits[index],
                    isDone: _controller.isCompleted(
                      partHabits[index].id,
                      selectedDate,
                    ),
                    streak: _controller.currentStreak(partHabits[index].id),
                    onToggle: () {
                      _controller.toggleHabit(
                        partHabits[index].id,
                        selectedDate,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return slivers;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final today = _controller.today;
        final selectedDate = _controller.selectedDate;
        final habits = _controller.habits;
        final isToday = isSameDay(selectedDate, today);
        final windowEnd = _windowEnd.isAfter(today) ? today : _windowEnd;

        return CustomScrollView(
          key: const PageStorageKey('today-scroll'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              automaticallyImplyLeading: false,
              title: const Text('Today'),
              actions: [
                if (!isToday)
                  IconButton(
                    tooltip: 'Jump to today',
                    onPressed: _goToToday,
                    icon: const Icon(Icons.today_rounded),
                  ),
              ],
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Your checklist is clear',
                  message:
                      'Create your first daily habit. It will show up here, '
                      'ready to check off.',
                  action: FilledButton.icon(
                    onPressed: _openAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                sliver: SliverToBoxAdapter(
                  child: _WeekStrip(
                    windowEnd: windowEnd,
                    today: today,
                    selectedDate: selectedDate,
                    onSelect: _controller.selectDate,
                    onPrevious: () => _shiftWindow(-7),
                    onNext: windowEnd.isBefore(today)
                        ? () => _shiftWindow(7)
                        : null,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _DailyProgressCard(
                    selectedDate: selectedDate,
                    today: today,
                    done: _controller.completedCount(selectedDate),
                    total: habits.length,
                    onAdd: _openAddHabit,
                  ),
                ),
              ),
              ..._buildChecklistSlivers(context, selectedDate),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ],
        );
      },
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.windowEnd,
    required this.today,
    required this.selectedDate,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime windowEnd;
  final DateTime today;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final start = addDays(windowEnd, -6);
    final days = [
      for (var offset = 0; offset < 7; offset++) addDays(start, offset)
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous week',
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  dateRangeLabel(start, windowEnd),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next week',
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: _DayCell(
                    date: day,
                    selected: isSameDay(day, selectedDate),
                    isToday: isSameDay(day, today),
                    onTap: () => onSelect(day),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  void _handleTap() {
    HapticFeedback.selectionClick();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected
        ? scheme.onPrimary
        : isToday
            ? scheme.primary
            : scheme.onSurface;
    final dotColor = isToday
        ? (selected ? scheme.onPrimary : scheme.primary)
        : Colors.transparent;

    return Semantics(
      button: true,
      selected: selected,
      label: '${longDate(date)}${isToday ? ', today' : ''}',
      excludeSemantics: true,
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isToday && !selected ? scheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _handleTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 66),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      weekdayNarrow(date),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: foreground.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${date.day}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.selectedDate,
    required this.today,
    required this.done,
    required this.total,
    required this.onAdd,
  });

  final DateTime selectedDate;
  final DateTime today;
  final int done;
  final int total;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isToday = isSameDay(selectedDate, today);
    final progress = total == 0 ? 0.0 : done / total;
    final allDone = total > 0 && done == total;

    final String message;
    if (allDone) {
      message = isToday
          ? 'All done for today. Enjoy the momentum.'
          : 'All done for this day.';
    } else if (done == 0) {
      message = isToday
          ? 'A fresh start. Pick one easy habit to begin.'
          : 'Nothing checked off for this day yet.';
    } else if (progress >= 0.5) {
      message = isToday
          ? 'More than halfway there. Keep the momentum.'
          : 'More than halfway there.';
    } else {
      message = isToday
          ? 'Good start. One habit at a time.'
          : 'Good start for this day.';
    }

    final foreground = scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                allDone
                    ? Icons.celebration_rounded
                    : Icons.calendar_today_rounded,
                size: 18,
                color: foreground,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  relativeDateLabel(selectedDate, today),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily progress',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done of $total complete',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ProgressRing(
                progress: progress,
                size: 92,
                strokeWidth: 9,
                color: scheme.primary,
                trackColor: foreground.withValues(alpha: 0.15),
                labelColor: foreground,
                semanticLabel: '$done of $total habits complete',
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ],
      ),
    );
  }
}
