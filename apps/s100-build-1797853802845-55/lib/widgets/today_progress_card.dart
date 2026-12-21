import 'package:flutter/material.dart';

import '../theme.dart';

class TodayProgressCard extends StatelessWidget {
  const TodayProgressCard({
    super.key,
    required this.completed,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final int completed;
  final int total;
  final double progress;
  final bool allDone;

  String get _message {
    if (total == 0) return 'Add a habit to begin your checklist.';
    if (allDone) return 'Every habit checked off. Enjoy your day.';
    if (completed == 0) return 'A fresh start. Pick one habit to begin.';
    if (progress < 0.5) return 'Good start. Keep going at your own pace.';
    return 'Almost there. One step at a time.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final appColors = AppColors.of(context);

    final cardColor =
        allDone ? appColors.successContainer : scheme.surfaceContainerHigh;
    final onCard = allDone ? appColors.onSuccessContainer : scheme.onSurface;
    final onCardMuted = allDone
        ? appColors.onSuccessContainer.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;
    final accent = allDone ? appColors.success : scheme.primary;
    final trackColor = allDone
        ? appColors.onSuccessContainer.withValues(alpha: 0.16)
        : scheme.surfaceContainerHighest;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              height: 84,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0.0,
                        end: progress.clamp(0.0, 1.0).toDouble(),
                      ),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: trackColor,
                          color: accent,
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: onCard,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    allDone ? 'All done today' : "Today's progress",
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: onCard, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    total == 0
                        ? 'No habits yet'
                        : '$completed of $total habits done',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: onCardMuted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (allDone) ...[
                        Icon(Icons.check_circle, size: 18, color: accent),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          _message,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: onCardMuted,
                            fontWeight:
                                allDone ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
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
