import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/formatting.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/habit_visuals.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggle(BuildContext context, Habit habit) {
    final wasAllDone = store.allDoneToday;
    HapticFeedback.selectionClick();
    store.toggleToday(habit.id);
    if (!wasAllDone && store.allDoneToday) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
              content: Text('All habits done for today. Nice work.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = store.today;
        final habits = store.habits;
        final done = store.completedTodayCount;
        final empty = habits.isEmpty;
        final addButton = FilledButton.icon(
          onPressed: () => showHabitEditor(context, store),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Habit'),
        );

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              pinned: true,
              backgroundColor: scheme.surface,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              title: const Text('Today'),
              actions: [
                if (!empty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: addButton,
                    ),
                  ),
              ],
            ),
            if (empty)
              SliverToBoxAdapter(
                child: AppEmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A fresh start',
                  message:
                      'Add your first habit and build a daily checklist that works for you.',
                  actionLabel: 'Add habit',
                  onAction: () => showHabitEditor(context, store),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _ProgressCard(
                    today: today,
                    done: done,
                    total: habits.length,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Daily checklist',
                    trailing: CountPill(
                      label:
                          '${habits.length} habit${habits.length == 1 ? '' : 's'}',
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index.isOdd) return const SizedBox(height: 12);
                      final habit = habits[index ~/ 2];
                      return TodayHabitTile(
                        habit: habit,
                        today: today,
                        onToggle: () => _toggle(context, habit),
                      );
                    },
                    childCount: habits.length * 2 - 1,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.today,
    required this.done,
    required this.total,
  });

  final DateTime today;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = HabitSemanticColors.of(context);
    final fraction = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final allDone = total > 0 && done == total;
    final percent = (fraction * 100).round();
    final message = allDone
        ? 'Every habit is checked off. Enjoy the rest of your day.'
        : done == 0
            ? 'A calm start. Check off your first habit whenever you are ready.'
            : 'Keep going, every check mark adds up.';
    final foreground = scheme.onPrimaryContainer;

    return Semantics(
      container: true,
      label: 'Daily progress: $done of $total habits complete',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatFullDate(today),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: foreground.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$done of $total done',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          allDone ? Icons.task_alt_rounded : Icons.eco_rounded,
                          size: 18,
                          color: allDone
                              ? semantic.success
                              : foreground.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: foreground.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            _ProgressRing(
              fraction: fraction,
              percent: percent,
              allDone: allDone,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.fraction,
    required this.percent,
    required this.allDone,
  });

  final double fraction;
  final int percent;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = HabitSemanticColors.of(context);
    final foreground = scheme.onPrimaryContainer;

    return SizedBox(
      width: 84,
      height: 84,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: fraction),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: foreground.withValues(alpha: 0.16),
                  color: allDone ? semantic.success : scheme.primary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$percent%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
