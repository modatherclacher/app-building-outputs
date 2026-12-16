import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({
    super.key,
    required this.state,
    required this.onExplore,
  });

  final AppState state;
  final VoidCallback onExplore;

  String _countLabel(int count) {
    if (count == 0) return 'لا حجوزات';
    if (count == 1) return 'حجز واحد';
    if (count == 2) return 'حجزان';
    return '$count حجوزات';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bookings = state.bookings;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'حجوزاتي',
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Text(
                        _countLabel(bookings.length),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'تابع حجوزاتك القادمة وأدرها بسهولة.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (bookings.isEmpty)
            EmptyState(
              icon: Icons.confirmation_number_outlined,
              title: 'لا حجوزات بعد',
              message: 'احجز موقفك الأول وستجده هنا مع كل التفاصيل.',
              actionLabel: 'استكشف المواقف',
              actionIcon: Icons.local_parking_rounded,
              onAction: onExplore,
            )
          else
            for (final booking in bookings)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: _BookingCard(
                  booking: booking,
                  onCancel: () => _confirmCancel(context, booking),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, Booking booking) async {
    final sheetDuration =
        state.reduceMotion ? Duration.zero : const Duration(milliseconds: 260);
    Haptics.light(state);

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      constraints: const BoxConstraints(maxWidth: 560),
      sheetAnimationStyle: AnimationStyle(
        duration: sheetDuration,
        reverseDuration: state.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
      ),
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final s = theme.colorScheme;
        return Material(
          color: s.surface,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadii.xxl),
            ),
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: s.outline,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: s.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.event_busy_rounded,
                        color: s.onErrorContainer,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'إلغاء الحجز؟',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            booking.spot.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: s.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'سيتم تحرير مكانك في ${booking.spot.name}. يمكنك التراجع فوراً بعد الإلغاء.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: s.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: s.error,
                    foregroundColor: s.onError,
                  ),
                  icon: const Icon(Icons.event_busy_rounded, size: 20),
                  label: const Text('نعم، ألغِ الحجز'),
                ),
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                  child: const Text('احتفظ بالحجز'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    final removed = state.cancelBooking(booking.id);
    if (removed == null) return;
    Haptics.medium(state);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('تم إلغاء حجز ${booking.spot.name}'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            state.restoreBooking(removed);
            Haptics.selection(state);
          },
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.onCancel});

  final Booking booking;
  final VoidCallback onCancel;

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'غداً';
    return '${date.day}/${date.month}';
  }

  String _durationText(int hours) {
    if (hours == 1) return 'ساعة';
    if (hours == 2) return 'ساعتان';
    return '$hours ساعات';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spot = booking.spot;
    final status = booking.statusAt(DateTime.now());
    final localizations = MaterialLocalizations.of(context);
    final start = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(booking.start),
      alwaysUse24HourFormat: true,
    );
    final end = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(booking.end),
      alwaysUse24HourFormat: true,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiTile(emoji: spot.emoji),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spot.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${spot.area} · ${spot.street}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _BookingStatusPill(status: status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _DetailRow(
            icon: Icons.calendar_today_rounded,
            text: '${_dayLabel(booking.start)} · $start - $end',
          ),
          const SizedBox(height: AppSpacing.xs),
          _DetailRow(
            icon: Icons.payments_rounded,
            text:
                '\$${booking.total.toStringAsFixed(2)} · ${_durationText(booking.hours)}',
          ),
          if (status != BookingStatus.ended) ...[
            const SizedBox(height: AppSpacing.sm),
            Divider(color: scheme.outlineVariant),
            const SizedBox(height: AppSpacing.xxs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: onCancel,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.error,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs,
                  ),
                ),
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('إلغاء الحجز'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _BookingStatusPill extends StatelessWidget {
  const _BookingStatusPill({required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final statusColors = Theme.of(context).extension<CarSpotColors>()!;
    final (Color background, Color foreground) = switch (status) {
      BookingStatus.upcoming => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      BookingStatus.active => (
          statusColors.successContainer,
          statusColors.onSuccessContainer,
        ),
      BookingStatus.ended => (
          scheme.surfaceContainerHigh,
          scheme.onSurfaceVariant,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: foreground),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
