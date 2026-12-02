import 'package:flutter/material.dart';

import '../state.dart';

/// شاشة الإعدادات: وضع السمة (نظام/فاتح/داكن)، عدد أعمدة الشبكة،
/// وإدارة الصور المحفوظة للمشاهدة دون إنترنت.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('المظهر', style: theme.textTheme.titleSmall),
        ),
        RadioGroup<ThemeMode>(
          groupValue: state.themeMode,
          onChanged: (mode) => state.setThemeMode(mode!),
          child: Column(
            children: [
              RadioListTile<ThemeMode>(
                value: ThemeMode.system,
                title: const Text('حسب النظام'),
                secondary: const Icon(Icons.brightness_auto_outlined),
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.light,
                title: const Text('فاتح'),
                secondary: const Icon(Icons.light_mode_outlined),
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.dark,
                title: const Text('داكن'),
                secondary: const Icon(Icons.dark_mode_outlined),
              ),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          title: const Text('عدد أعمدة الشبكة'),
          subtitle: Slider(
            value: state.gridColumns.toDouble(),
            min: 2,
            max: 5,
            divisions: 3,
            label: '${state.gridColumns}',
            onChanged: (value) => state.setGridColumns(value.round()),
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('المشاهدة دون إنترنت', style: theme.textTheme.titleSmall),
        ),
        ListTile(
          leading: const Icon(Icons.offline_pin_outlined),
          title: const Text('صور محفوظة'),
          trailing: Text('${state.offlineCount}'),
        ),
        ListTile(
          leading: const Icon(Icons.delete_outline),
          title: const Text('مسح الذاكرة المؤقتة'),
          enabled: state.offlineCount > 0,
          onTap: state.clearOfflineCache,
        ),
        const Divider(),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('حول التطبيق'),
          subtitle: Text('معرض صور 1.0.0 — صور من Lorem Picsum'),
        ),
      ],
    );
  }
}
