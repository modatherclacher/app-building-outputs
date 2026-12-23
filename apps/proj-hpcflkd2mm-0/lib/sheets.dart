import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog.dart';
import 'controller.dart';
import 'models.dart';
import 'widgets/common.dart';

Future<T?> showDetentSheet<T>({
  required BuildContext context,
  required Widget Function(
          BuildContext context, ScrollController scrollController)
      builder,
  double initial = 0.7,
  double min = 0.45,
  double max = 0.92,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    elevation: 0,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: initial,
        minChildSize: min,
        maxChildSize: max,
        snap: true,
        snapSizes: [initial, max],
        builder: (context, scrollController) {
          return Material(
            color: theme.colorScheme.surfaceContainerLow,
            elevation: 3,
            shadowColor: theme.colorScheme.shadow,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            clipBehavior: Clip.antiAlias,
            child: builder(context, scrollController),
          );
        },
      );
    },
  );
}

Future<void> showTabsSheet(
  BuildContext context,
  FastBrowserController controller,
) {
  return showDetentSheet<void>(
    context: context,
    initial: 0.8,
    min: 0.45,
    max: 0.92,
    builder: (context, scrollController) {
      return _TabsSheet(
          controller: controller, scrollController: scrollController);
    },
  );
}

Future<void> showProtectionSheet(
  BuildContext context,
  FastBrowserController controller,
) {
  return showDetentSheet<void>(
    context: context,
    initial: 0.78,
    min: 0.55,
    max: 0.94,
    builder: (context, scrollController) {
      return _ProtectionSheet(
        controller: controller,
        scrollController: scrollController,
      );
    },
  );
}

class _TabsSheet extends StatelessWidget {
  const _TabsSheet({required this.controller, required this.scrollController});

  final FastBrowserController controller;
  final ScrollController scrollController;

  void _createTab(BuildContext context, {required bool isPrivate}) {
    final created = controller.newTab(isPrivate: isPrivate);
    if (created == null) return;
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final privateTabs =
            controller.tabs.where((tab) => tab.isPrivate).toList();
        final regularTabs =
            controller.tabs.where((tab) => !tab.isPrivate).toList();
        final atLimit = controller.tabs.length >= FastBrowserController.maxTabs;
        final activeId = controller.activeTabId;

        return Column(
          children: [
            SheetHeader(
              title: 'Tabs',
              subtitle: '${controller.tabs.length} open',
              onClose: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  if (privateTabs.isNotEmpty) ...[
                    _GroupHeader(
                      icon: Icons.visibility_off_rounded,
                      label: 'Private tabs',
                      action: TextButton(
                        onPressed: controller.closePrivateTabs,
                        child: const Text('Close all'),
                      ),
                    ),
                    for (final tab in privateTabs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _TabTile(
                          tab: tab,
                          active: tab.id == activeId,
                          onTap: () {
                            controller.selectTab(tab.id);
                            Navigator.of(context).pop();
                          },
                          onClose: () => controller.closeTab(tab.id),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                  if (regularTabs.isNotEmpty) ...[
                    if (privateTabs.isNotEmpty)
                      const _GroupHeader(
                        icon: Icons.tab_rounded,
                        label: 'Open tabs',
                      ),
                    for (final tab in regularTabs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _TabTile(
                          tab: tab,
                          active: tab.id == activeId,
                          onTap: () {
                            controller.selectTab(tab.id);
                            Navigator.of(context).pop();
                          },
                          onClose: () => controller.closeTab(tab.id),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            if (atLimit)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Text(
                  'Tab limit reached. Close a tab to open another.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: atLimit
                            ? null
                            : () => _createTab(context, isPrivate: false),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New tab'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: atLimit
                            ? null
                            : () => _createTab(context, isPrivate: true),
                        icon: const Icon(Icons.visibility_off_outlined),
                        label: const Text('Private'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.icon,
    required this.label,
    this.action,
  });

  final IconData icon;
  final String label;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class _TabTile extends StatelessWidget {
  const _TabTile({
    required this.tab,
    required this.active,
    required this.onTap,
    required this.onClose,
  });

  final BrowserTab tab;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final destination = tab.destination;
    final page = destination is ArticleDestination
        ? PageCatalog.byId(destination.pageId)
        : null;

    Widget leading;
    if (tab.status == TabStatus.error) {
      leading = IconBadge(
        icon: Icons.explore_off_rounded,
        size: 44,
        background: scheme.errorContainer,
        foreground: scheme.onErrorContainer,
      );
    } else if (tab.isPrivate) {
      leading = IconBadge(
        icon: Icons.visibility_off_rounded,
        size: 44,
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
      );
    } else if (page != null) {
      leading = EmojiBadge(emoji: page.emoji, size: 44);
    } else if (destination is SearchDestination) {
      leading = IconBadge(icon: Icons.search_rounded, size: 44);
    } else {
      leading = IconBadge(icon: Icons.home_rounded, size: 44);
    }

    var title = tab.title;
    if (destination is HomeDestination &&
        tab.isPrivate &&
        tab.status != TabStatus.error) {
      title = 'Private tab';
    }

    String subtitle;
    if (tab.status == TabStatus.loading) {
      subtitle = 'Loading...';
    } else if (tab.status == TabStatus.error) {
      subtitle = 'Page not available';
    } else {
      subtitle = switch (destination) {
        HomeDestination() => 'Start page',
        SearchDestination(:final query) => 'Search: $query',
        ArticleDestination() => tab.addressText,
        null => 'Start page',
      };
    }
    if (active) subtitle = 'Current tab · $subtitle';

    final foreground = active ? scheme.onSecondaryContainer : scheme.onSurface;
    final secondary =
        active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;

    return Material(
      color: active ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: active ? scheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (active)
                          Padding(
                            padding: const EdgeInsets.only(top: 2, right: 6),
                            child: Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: scheme.primary,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close tab',
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
                color: secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProtectionSheet extends StatelessWidget {
  const _ProtectionSheet({
    required this.controller,
    required this.scrollController,
  });

  final FastBrowserController controller;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final total = controller.totalBlocked;
        return Column(
          children: [
            SheetHeader(
              title: 'Protection report',
              subtitle: 'Since you opened FastBrowser',
              onClose: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.shield_rounded,
                                size: 30,
                                color: scheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$total',
                                    style:
                                        theme.textTheme.displaySmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      height: 1,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    total == 1
                                        ? 'item kept out of your way'
                                        : 'items kept out of your way',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Ads, trackers and pop-ups are counted as you browse. Private tabs count too, and this report clears when you close the app.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.campaign_outlined,
                            label: 'Ads',
                            count: controller.totalAdsBlocked,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.track_changes_rounded,
                            label: 'Trackers',
                            count: controller.trackersBlocked,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.window_rounded,
                            label: 'Pop-ups',
                            count: controller.totalPopupsBlocked,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Blocking',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Material(
                    color: scheme.surfaceContainerHigh,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: IconBadge(
                            icon: Icons.ads_click_rounded,
                            background: scheme.secondaryContainer,
                            foreground: scheme.onSecondaryContainer,
                          ),
                          title: Text(
                            'Block ads and trackers',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            'Hides sponsored cards and tracking requests.',
                          ),
                          value: controller.blockAds,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            controller.setBlockAds(value);
                          },
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                        const Divider(),
                        SwitchListTile(
                          secondary: IconBadge(
                            icon: Icons.window_rounded,
                            background: scheme.tertiaryContainer,
                            foreground: scheme.onTertiaryContainer,
                          ),
                          title: Text(
                            'Block pop-ups',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            'Keeps unexpected windows from opening.',
                          ),
                          value: controller.blockPopups,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            controller.setBlockPopups(value);
                          },
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Counts grow as you open new pages. Your choices apply right away.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
