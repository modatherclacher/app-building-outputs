import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  DateTime _checkedAt = DateTime.now();

  void _refresh() {
    HapticFeedback.selectionClick();
    setState(() => _checkedAt = DateTime.now());
  }

  Future<void> _copySummary() async {
    final summary = _collectDetails(context).toSummary();
    await Clipboard.setData(ClipboardData(text: summary));
    HapticFeedback.selectionClick();
    if (!mounted) {
      return;
    }
    showAppSnackBar(context, 'Device summary copied.');
  }

  _DeviceDetails _collectDetails(BuildContext context) {
    final media = MediaQuery.of(context);
    final now = _checkedAt;
    final rawVersion = Platform.operatingSystemVersion.trim();
    final osVersion = rawVersion.isEmpty
        ? 'Unknown'
        : rawVersion.replaceAll(RegExp(r'\s+'), ' ');
    final cores = Platform.numberOfProcessors;
    final textScale = (media.textScaler.scale(1.0) * 100).round();

    return _DeviceDetails(
      checkedAt: now,
      system: [
        _InfoItem(
          Icons.devices_other_rounded,
          'Operating system',
          _friendlyOsName(Platform.operatingSystem),
        ),
        _InfoItem(Icons.info_outline_rounded, 'OS version', osVersion),
        _InfoItem(
          Icons.memory_rounded,
          'Processor cores',
          '$cores ${cores == 1 ? 'core' : 'cores'}',
        ),
        _InfoItem(
          Icons.schedule_rounded,
          'Time zone',
          '${now.timeZoneName} (UTC${_formatOffset(now.timeZoneOffset)})',
        ),
        _InfoItem(Icons.today_rounded, 'Local date', formatNoteDate(now)),
      ],
      display: [
        _InfoItem(
          Icons.aspect_ratio_rounded,
          'Screen size',
          '${media.size.width.round()} × ${media.size.height.round()} logical pixels',
        ),
        _InfoItem(
          Icons.grid_on_rounded,
          'Pixel density',
          '${media.devicePixelRatio.toStringAsFixed(2)}x',
        ),
        _InfoItem(
          Icons.screen_rotation_rounded,
          'Orientation',
          media.orientation == Orientation.portrait ? 'Portrait' : 'Landscape',
        ),
        _InfoItem(
          Icons.text_fields_rounded,
          'Text size',
          '$textScale% of system default',
        ),
      ],
      app: [
        _InfoItem(Icons.apps_rounded, 'App version', '$appName $appVersion'),
        _InfoItem(Icons.lock_outline_rounded, 'Data storage',
            'In memory for this session'),
        _InfoItem(Icons.offline_bolt_rounded, 'Network',
            'Not used, works fully offline'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final details = _collectDetails(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 22,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'On-device details',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'A quick look at this device and display. Nothing is collected or sent anywhere.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const _SectionTitle('System'),
        const SizedBox(height: 8),
        _InfoCard(items: details.system),
        const SizedBox(height: 20),
        const _SectionTitle('Display'),
        const SizedBox(height: 8),
        _InfoCard(items: details.display),
        const SizedBox(height: 20),
        const _SectionTitle('App'),
        const SizedBox(height: 8),
        _InfoCard(items: details.app),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Refresh details'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _copySummary,
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy summary'),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Last checked at ${formatClock(details.checkedAt)}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style:
            theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.items});

  final List<_InfoItem> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            _InfoRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.item});

  final _InfoItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(item.icon, size: 20, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurface,
                    height: 1.35,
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

class _InfoItem {
  const _InfoItem(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

class _DeviceDetails {
  const _DeviceDetails({
    required this.system,
    required this.display,
    required this.app,
    required this.checkedAt,
  });

  final List<_InfoItem> system;
  final List<_InfoItem> display;
  final List<_InfoItem> app;
  final DateTime checkedAt;

  String toSummary() {
    final entries = <_InfoItem>[...system, ...display, ...app];
    final lines =
        entries.map((item) => '${item.label}: ${item.value}').join('\n');
    return '$appName $appVersion\n$lines';
  }
}

String _friendlyOsName(String os) {
  switch (os) {
    case 'android':
      return 'Android';
    case 'ios':
      return 'iOS';
    case 'linux':
      return 'Linux';
    case 'macos':
      return 'macOS';
    case 'windows':
      return 'Windows';
    case 'fuchsia':
      return 'Fuchsia';
    default:
      if (os.isEmpty) {
        return 'Unknown';
      }
      return '${os[0].toUpperCase()}${os.substring(1)}';
  }
}

String _formatOffset(Duration offset) {
  final sign = offset.isNegative ? '-' : '+';
  final totalMinutes = offset.inMinutes.abs();
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  return '$sign${twoDigits(hours)}:${twoDigits(minutes)}';
}
