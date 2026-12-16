import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/theme_control.dart';
import 'spot_sheet.dart';

enum SpotFilter { all, covered, ev, open24 }

extension SpotFilterX on SpotFilter {
  String get label => switch (this) {
        SpotFilter.all => 'الكل',
        SpotFilter.covered => 'مغطى',
        SpotFilter.ev => 'شحن كهربائي',
        SpotFilter.open24 => 'مفتوح 24 ساعة',
      };

  IconData get icon => switch (this) {
        SpotFilter.all => Icons.grid_view_rounded,
        SpotFilter.covered => Icons.roofing_rounded,
        SpotFilter.ev => Icons.ev_station_rounded,
        SpotFilter.open24 => Icons.nightlight_round,
      };

  bool matches(ParkingSpot spot) => switch (this) {
        SpotFilter.all => true,
        SpotFilter.covered => spot.features.contains(SpotFeature.covered),
        SpotFilter.ev => spot.features.contains(SpotFeature.ev),
        SpotFilter.open24 => spot.open24,
      };
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.state,
    required this.onOpenBookings,
  });

  final AppState state;
  final VoidCallback onOpenBookings;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _query = '';
  SpotFilter _filter = SpotFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<ParkingSpot> _visibleSpots() {
    final q = _query.trim().toLowerCase();
    return widget.state.spots.where((spot) {
      if (!_filter.matches(spot)) return false;
      if (q.isEmpty) return true;
      return spot.name.toLowerCase().contains(q) ||
          spot.area.contains(q) ||
          spot.street.contains(q);
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _query = '';
      _filter = SpotFilter.all;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: widget.state.motion(AppMotion.base),
        curve: AppMotion.standard,
      );
    }
    Haptics.selection(widget.state);
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() {});
    Haptics.light(widget.state);
  }

  Future<void> _openSpot(ParkingSpot spot) async {
    Haptics.light(widget.state);
    final available = widget.state.availableAt(spot);
    final hours = await showSpotSheet(
      context,
      state: widget.state,
      spot: spot,
      available: available,
    );
    if (!mounted || hours == null) return;
    widget.state.reserve(spot, hours);
    Haptics.medium(widget.state);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('تم حجز ${spot.name} لمدة ${_durationText(hours)}'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'عرض',
          onPressed: widget.onOpenBookings,
        ),
      ),
    );
  }

  String _durationText(int hours) {
    if (hours == 1) return 'ساعة';
    if (hours == 2) return 'ساعتين';
    return '$hours ساعات';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spots = _visibleSpots();
    final showBanner = _query.trim().isEmpty;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _refresh,
        color: scheme.primary,
        backgroundColor: scheme.surfaceContainerHigh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                0,
              ),
              child: _ExploreHeader(state: widget.state),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                'ابحث عن موقفك',
                style: theme.textTheme.displaySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                'مواقف مختارة قريبة منك، ومتاحة الآن.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'ابحث باسم الموقف أو الحي',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            if (showBanner) ...[
              const SizedBox(height: AppSpacing.md),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _NightBanner(),
              ),
            ],
            SizedBox(height: showBanner ? AppSpacing.lg : AppSpacing.md),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: SpotFilter.values.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final filter = SpotFilter.values[index];
                  return _FilterChip(
                    filter: filter,
                    selected: filter == _filter,
                    onTap: () {
                      if (_filter == filter) return;
                      setState(() => _filter = filter);
                      Haptics.selection(widget.state);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: SectionTitle(
                title: 'قريب منك',
                trailing: '${spots.length} مواقف',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (spots.isEmpty)
              EmptyState(
                icon: Icons.local_parking_rounded,
                title: 'لا توجد مواقف مطابقة',
                message: 'جرّب توسيع البحث أو إزالة بعض الفلاتر.',
                actionLabel: 'مسح البحث والفلاتر',
                actionIcon: Icons.refresh_rounded,
                onAction: _clearFilters,
              )
            else
              for (final spot in spots)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: _SpotCard(
                    spot: spot,
                    free: widget.state.availableAt(spot),
                    ringDuration: widget.state.motion(AppMotion.slow),
                    onTap: () => _openSpot(spot),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _ExploreHeader extends StatelessWidget {
  const _ExploreHeader({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        const BrandMark(size: 44),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CarSpot', style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                'مواقف قريبة منك',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        ThemeQuickToggle(state: state),
      ],
    );
  }
}

class _NightBanner extends StatelessWidget {
  const _NightBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final blend = Color.alphaBlend(
      scheme.secondaryContainer.withValues(alpha: 0.35),
      scheme.surfaceContainerHigh,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: scheme.outlineVariant),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [scheme.primaryContainer, blend],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.55),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.nightlight_round,
              size: 24,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سهرات أهدأ',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'مواقف مضاءة ومفتوحة حتى الصباح، لتبدأ ليلتك بموقف جاهز.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.filter,
    required this.selected,
    required this.onTap,
  });

  final SpotFilter filter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final foreground =
        selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: 'تصفية: ${filter.label}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outline,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? Icons.check_rounded : filter.icon,
                    size: 16,
                    color: foreground,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    filter.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotCard extends StatelessWidget {
  const _SpotCard({
    required this.spot,
    required this.free,
    required this.ringDuration,
    required this.onTap,
  });

  final ParkingSpot spot;
  final int free;
  final Duration ringDuration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final availability = spot.availabilityFor(free);

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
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
                      _DistanceBadge(distanceKm: spot.distanceKm),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      AvailabilityRing(
                        free: free,
                        total: spot.total,
                        availability: availability,
                        duration: ringDuration,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatusPill(availability: availability),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              availability.helper,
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${spot.pricePerHour.toStringAsFixed(2)}',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'للساعة',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Divider(color: scheme.outlineVariant),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: scheme.secondary,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            spot.rating.toStringAsFixed(1),
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                      for (final feature in spot.features.take(3))
                        FeatureMini(feature: feature),
                      if (spot.open24) const OpenAllDayTag(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DistanceBadge extends StatelessWidget {
  const _DistanceBadge({required this.distanceKm});

  final double distanceKm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.near_me_rounded,
            size: 13,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            '${distanceKm.toStringAsFixed(1)} كم',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
