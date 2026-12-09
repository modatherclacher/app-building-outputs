import 'package:flutter/material.dart';

import '../state.dart';
import 'launcher.dart';
import 'lock.dart';
import 'phone.dart' show ContactsScreen;
import 'widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const accents = [
      Color(0xFF6C5CE7), Color(0xFF00B894), Color(0xFF0984E3),
      Color(0xFFE84393), Color(0xFFE17055), Color(0xFF00CEC9),
      Color(0xFFE5B93C), Color(0xFF74B9FF),
    ];

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => ScreenPage(
        title: 'الإعدادات',
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            GlassCard(
              onTap: () => openApp(context, ProfileScreen(state: state)),
              child: Row(
                children: [
                  const Text('🧑🏻‍💻', style: TextStyle(fontSize: 34)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('مالك الهاتف', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
                        Text('عرض الملف الشخصي', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_left_rounded, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
            SectionTitle('الاتصال'),
            _switchTile(Icons.wifi_rounded, 'واي فاي', 'شبكة موبايلي-5G', state.wifi && !state.airplane, (v) {
              state.wifi = v;
              state.notify();
            }),
            _switchTile(Icons.bluetooth_rounded, 'بلوتوث', 'غير متصل', state.bluetooth && !state.airplane, (v) {
              state.bluetooth = v;
              state.notify();
            }),
            _switchTile(Icons.airplanemode_active_rounded, 'وضع الطيران', 'إيقاف جميع الاتصالات', state.airplane, (v) {
              state.airplane = v;
              if (v) {
                state.wifi = false;
                state.bluetooth = false;
              }
              state.notify();
            }),
            _switchTile(Icons.do_not_disturb_on_rounded, 'عدم الإزعاج', 'إسكات التنبيهات', state.dnd, (v) {
              state.dnd = v;
              state.notify();
            }),
            SectionTitle('المظهر'),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.brightness_6_rounded, size: 20, color: scheme.primary),
                      const SizedBox(width: 12),
                      const Text('نمط العرض', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('تلقائي')),
                      ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
                    ],
                    selected: {state.themeMode},
                    onSelectionChanged: (selection) => state.setThemeMode(selection.first),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.palette_rounded, size: 20, color: scheme.primary),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('لون التمييز', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: accents
                        .map((c) => GestureDetector(
                              onTap: () => state.setAccent(c),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c,
                                  border: state.accent == c
                                      ? Border.all(color: scheme.onSurface, width: 3)
                                      : null,
                                ),
                                child: state.accent == c
                                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                                    : null,
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            SectionTitle('التخصيص'),
            _navTile(Icons.wallpaper_rounded, 'الخلفيات', 'اختر خلفيتك المفضلة', () => openApp(context, WallpapersScreen(state: state))),
            _navTile(Icons.lock_rounded, 'قفل الشاشة', 'جرّب شاشة القفل برمز $kPasscode', () => openApp(context, LockScreen(state: state))),
            _navTile(Icons.notifications_rounded, 'الإشعارات', '${state.notifications.length} إشعارات', () => openApp(context, NotificationsScreen(state: state))),
            SectionTitle('حول'),
            _navTile(Icons.phone_android_rounded, 'حول الهاتف', 'موبايلي X1 Pro • OS 3.0', () => openApp(context, AboutScreen(state: state))),
          ],
        ),
      ),
    );
  }

  Widget _switchTile(IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Builder(
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Icon(icon, color: scheme.primary, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text(subtitle, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _navTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Builder(
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: scheme.primary, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text(subtitle, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left_rounded, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const specs = [
      (Icons.memory_rounded, 'المعالج', 'Octa-Core 3.2GHz'),
      (Icons.storage_rounded, 'الذاكرة', '8 غيغابايت RAM'),
      (Icons.sd_storage_rounded, 'التخزين', '128 غيغابايت'),
      (Icons.battery_full_rounded, 'البطارية', '5000 مللي أمبير'),
      (Icons.smartphone_rounded, 'الشاشة', 'AMOLED 120Hz'),
      (Icons.update_rounded, 'الإصدار', 'موبايلي OS 3.0.1'),
    ];

    return ScreenPage(
      title: 'حول الهاتف',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(child: const AppLogo(size: 100)),
            const SizedBox(height: 18),
            const Center(child: Text('موبايلي X1 Pro', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
            const SizedBox(height: 6),
            Center(child: Text('موبايلي OS 3.0 • إصدار 2026', style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant))),
            const SizedBox(height: 24),
            GlassCard(
              child: Column(
                children: [
                  for (final spec in specs) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Icon(spec.$1, size: 20, color: scheme.primary),
                          const SizedBox(width: 14),
                          Expanded(child: Text(spec.$2, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant))),
                          Text(spec.$3, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        ],
                      ),
                    ),
                    if (spec != specs.last) Divider(color: scheme.onSurface.withValues(alpha: 0.06)),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 26),
            Center(
              child: Text(
                'صُنع بـ 💜 باستخدام Flutter',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final msgCount = state.conversations.fold<int>(0, (sum, c) => sum + c.messages.length);

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => ScreenPage(
        title: 'الملف الشخصي',
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(child: const Text('🧑🏻‍💻', style: TextStyle(fontSize: 84))),
              const SizedBox(height: 10),
              const Center(child: Text('مالك الهاتف', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
              Center(child: Text('+966 55 000 1234', style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant))),
              const SizedBox(height: 24),
              GlassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _stat(context, '${state.callLog.length}', 'مكالمة'),
                    _divider(scheme),
                    _stat(context, '$msgCount', 'رسالة'),
                    _divider(scheme),
                    _stat(context, '${state.photos.length}', 'صورة'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    _menu(Icons.star_rounded, 'المفضلة', 'جهات الاتصال المفضلة', () => openApp(context, ContactsScreen(state: state))),
                    _divider(scheme),
                    _menu(Icons.wallpaper_rounded, 'الخلفيات', 'تغيير خلفية الشاشة الرئيسية', () => openApp(context, WallpapersScreen(state: state))),
                    _divider(scheme),
                    _menu(Icons.notifications_rounded, 'الإشعارات', 'إدارة الإشعارات', () => openApp(context, NotificationsScreen(state: state))),
                    _divider(scheme),
                    _menu(Icons.lock_rounded, 'قفل الشاشة', 'تجربة شاشة القفل', () => openApp(context, LockScreen(state: state))),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('هذا هاتفك، لا يمكنك تسجيل الخروج 😉'), behavior: SnackBarBehavior.floating),
                  );
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        Text(label, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _divider(ColorScheme scheme) => Container(width: 1, height: 30, color: scheme.onSurface.withValues(alpha: 0.08));

  Widget _menu(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Builder(
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return ListTile(
          onTap: onTap,
          leading: Icon(icon, color: scheme.primary),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
          trailing: Icon(Icons.chevron_left_rounded, color: scheme.onSurfaceVariant),
        );
      },
    );
  }
}

class WallpapersScreen extends StatelessWidget {
  const WallpapersScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => ScreenPage(
        title: 'الخلفيات',
        subtitle: 'اضغط لتطبيق الخلفية',
        body: GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.72,
          ),
          itemCount: kWallpapers.length,
          itemBuilder: (context, i) {
            final wallpaper = kWallpapers[i];
            final selected = i == state.wallpaperIndex;
            return GestureDetector(
              onTap: () {
                state.setWallpaper(i);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم تطبيق خلفية "${wallpaper.name}" 🎨'),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(milliseconds: 900),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: wallpaper.colors,
                  ),
                  border: selected ? Border.all(color: Theme.of(context).colorScheme.primary, width: 3) : null,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 12,
                      right: 14,
                      child: Text(
                        wallpaper.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    ),
                    if (selected)
                      Positioned(
                        top: 12,
                        left: 14,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).colorScheme.primary),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
