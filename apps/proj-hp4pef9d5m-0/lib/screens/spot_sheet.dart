import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

Future<int?> showSpotSheet(
  BuildContext context, {
  required AppState state,
  required ParkingSpot spot,
  required int available,
}) {
  final sheetDuration =
      state.reduceMotion ? Duration.zero : const Duration(milliseconds: 280);
  return showModalBottomSheet<int>(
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
          : const Duration(milliseconds: 220),
    ),
    builder: (sheetContext) {
      final height = MediaQuery.sizeOf(sheetContext).height * 0.88;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SizedBox(
          height: height,
          child: SpotSheet(state: state, spot: spot, available: available),
        ),
      );
    },
  );
}

class SpotSheet extends StatefulWidget {
  const SpotSheet({
    super.key,
    required this.state,
    required this.spot,
    required this.available,
  });

  final AppState state;
  final ParkingSpot spot;
  final int available;

  @override
  State<SpotSheet> createState() => _SpotSheetState();
}

class _SpotSheetState extends State<SpotSheet> {
  int _hours = 2;
  bool _notifyMe = false;

  String _durationLabel(int hours) {
    if (hours == 1) return 'ساعة';
    if (hours == 2) return 'ساعتان';
    return '$hours ساعات';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final spot = widget.spot;
    final isFull = widget.available <= 0;
    final availability = spot.availabilityFor(widget.available);
    final total = spot.pricePerHour * _hours;

    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.xxl),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.xxs,
            ),
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: scheme.outline,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EmojiTile(emoji: spot.emoji, size: 56),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(spot.name, style: theme.textTheme.titleLarge),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              '${spot.area}، ${spot.street}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'إغلاق',
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor: scheme.surfaceContainerHigh,
                          foregroundColor: scheme.onSurface,
                          side: BorderSide(color: scheme.outline),
                          shape: const CircleBorder(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusPill(availability: availability),
                      _MetaTag(
                        icon: Icons.star_rounded,
                        label: spot.rating.toStringAsFixed(1),
                        iconColor: scheme.secondary,
                      ),
                      _MetaTag(
                        icon: Icons.near_me_rounded,
                        label: '${spot.distanceKm.toStringAsFixed(1)} كم',
                      ),
                      if (spot.open24) const OpenAllDayTag(),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      AvailabilityRing(
                        free: widget.available,
                        total: spot.total,
                        availability: availability,
                        size: 64,
                        duration: widget.state.motion(AppMotion.slow),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isFull
                                  ? 'لا توجد أماكن الآن'
                                  : '${widget.available} من ${spot.total} مكاناً',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              isFull
                                  ? 'سيتحرر مكان قريباً على الأرجح'
                                  : availability.helper,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (isFull) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_rounded,
                            size: 20,
                            color: scheme.onErrorContainer,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'هذا الموقف ممتلئ حالياً. اختر موقفاً آخر أو فعّل التنبيه ليصلك إشعار عند توفر مكان.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (!isFull) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text('مدة الوقوف', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        for (final hours in const [1, 2, 3, 4]) ...[
                          if (hours > 1) const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: _HourOption(
                              label: _hoursLabelShort(hours),
                              selected: _hours == hours,
                              duration: widget.state.motion(AppMotion.fast),
                              onTap: () {
                                setState(() => _hours = hours);
                                Haptics.selection(widget.state);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(color: scheme.outlineVariant),
                    const SizedBox(height: AppSpacing.sm),
                    _PriceRow(
                      label: 'سعر الساعة',
                      value: '\$${spot.pricePerHour.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _PriceRow(label: 'المدة', value: _durationLabel(_hours)),
                    const SizedBox(height: AppSpacing.sm),
                    Divider(color: scheme.outlineVariant),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'الإجمالي',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.payments_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            'الدفع عند الوصول · تبدأ المدة بعد 20 دقيقة من الحجز',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Text('ما يوفره الموقف', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final feature in spot.features)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                feature.icon,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Text(
                                feature.label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الموقع',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              '${spot.street}، ${spot.area}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(
                top: BorderSide(color: scheme.outlineVariant),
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
                  if (isFull) ...[
                    FilledButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.block_rounded, size: 20),
                      label: const Text('ممتلئ الآن'),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _notifyMe = !_notifyMe);
                        Haptics.selection(widget.state);
                      },
                      icon: Icon(
                        _notifyMe
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_none_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _notifyMe
                            ? 'سنبلغك عند توفر مكان'
                            : 'أبلغني عند توفر مكان',
                      ),
                    ),
                  ] else
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pop(_hours),
                      icon: const Icon(Icons.local_parking_rounded, size: 20),
                      label: Text('احجز الآن · \$${total.toStringAsFixed(2)}'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _hoursLabelShort(int hours) {
    if (hours == 1) return 'ساعة';
    if (hours == 2) return 'ساعتان';
    return '$hours ساعات';
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor ?? scheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xxs),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _HourOption extends StatelessWidget {
  const _HourOption({
    required this.label,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: 'مدة الوقوف: $label',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outline,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  style: theme.textTheme.labelMedium!.copyWith(
                    color:
                        selected ? scheme.onPrimaryContainer : scheme.onSurface,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
