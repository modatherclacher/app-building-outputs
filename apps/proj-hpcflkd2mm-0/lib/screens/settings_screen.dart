import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../sheets.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onBrowse,
  });

  final FastBrowserController controller;
  final VoidCallback onBrowse;

  Future<void> _clearHistory(BuildContext context) async {
    if (controller.history.isEmpty) {
      showAppSnack(context, 'History is already empty');
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: 'Clear history?',
      message:
          'This removes every page from your history. It cannot be undone.',
      confirmLabel: 'Clear history',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    controller.clearHistory();
    showAppSnack(context, 'History cleared');
  }

  Future<void> _clearBrowsingData(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Clear browsing data?',
      message:
          'This removes your history and saved pages, closes open tabs, and starts fresh. Protection and appearance settings stay the same.',
      confirmLabel: 'Clear data',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    controller.clearBrowsingData();
    showAppSnack(context, 'Browsing data cleared');
  }

  void _openPrivateTab(BuildContext context) {
    HapticFeedback.lightImpact();
    final created = controller.newTab(isPrivate: true);
    if (created == null) {
      showAppSnack(context, 'Tab limit reached. Close a tab to open another.');
      return;
    }
    onBrowse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = controller.totalBlocked;
    final bothOn = controller.blockAds && controller.blockPopups;
    final bothOff = !controller.blockAds && !controller.blockPopups;
    final statusTitle = bothOn
        ? 'Protection is on'
        : bothOff
            ? 'Protection is off'
            : 'Partly protected';
    final statusDetail = total == 0
        ? 'Nothing blocked yet this session.'
        : total == 1
            ? '1 item kept out of your way this session.'
            : '$total items kept out of your way this session.';
    final historyCount = controller.history.length;
    final historySubtitle = historyCount == 0
        ? 'Nothing to clear yet'
        : historyCount == 1
            ? '1 page in history'
            : '$historyCount pages in history';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                bothOn
                                    ? Icons.shield_rounded
                                    : Icons.shield_outlined,
                                size: 28,
                                color: scheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    statusTitle,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    statusDetail,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.primary,
                            foregroundColor: scheme.onPrimary,
                          ),
                          onPressed: () =>
                              showProtectionSheet(context, controller),
                          icon: const Icon(Icons.shield_outlined),
                          label: const Text('View protection report'),
                        ),
                      ],
                    ),
                  ),
                  const _SettingsSectionLabel('Protection'),
                  _SettingsCard(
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
                  const _SettingsSectionLabel('Privacy'),
                  _SettingsCard(
                    children: [
                      ListTile(
                        leading: IconBadge(
                          icon: Icons.history_rounded,
                          background: scheme.secondaryContainer,
                          foreground: scheme.onSecondaryContainer,
                        ),
                        title: Text(
                          'Clear history',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(historySubtitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _clearHistory(context),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: IconBadge(
                          icon: Icons.visibility_off_outlined,
                          background: scheme.tertiaryContainer,
                          foreground: scheme.onTertiaryContainer,
                        ),
                        title: Text(
                          'Open a private tab',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text('Browse without saving history'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _openPrivateTab(context),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: IconBadge(
                          icon: Icons.delete_sweep_outlined,
                          background: scheme.surfaceContainerHighest,
                          foreground: scheme.onSurfaceVariant,
                        ),
                        title: Text(
                          'Clear browsing data',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text(
                          'History, saved pages and open tabs',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _clearBrowsingData(context),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                    ],
                  ),
                  const _SettingsSectionLabel('Appearance'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('System'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('Light'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('Dark'),
                              ),
                            ],
                            selected: {controller.themeMode},
                            onSelectionChanged: (selection) {
                              HapticFeedback.selectionClick();
                              controller.setThemeMode(selection.first);
                            },
                            showSelectedIcon: false,
                            expandedInsets: EdgeInsets.zero,
                            style: ButtonStyle(
                              textStyle: WidgetStatePropertyAll(
                                theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Follows your device setting when System is selected.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const _SettingsSectionLabel('About'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconBadge(
                          icon: Icons.travel_explore_rounded,
                          size: 44,
                          background: scheme.secondaryContainer,
                          foreground: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FastBrowser',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Version 1.0.0',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'A calmer, faster way to browse. Pages come from a hand-picked library included with this edition, so every feature works without a connection.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  const _SettingsSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        label,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
