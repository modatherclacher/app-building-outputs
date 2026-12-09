import 'dart:async';

import 'package:flutter/material.dart';

import '../state.dart';
import 'info.dart';
import 'lock.dart';
import 'media.dart';
import 'messages.dart';
import 'phone.dart';
import 'settings.dart';
import 'tools.dart';
import 'widgets.dart';

class AppEntry {
  const AppEntry(this.name, this.icon, this.colors, this.builder);
  final String name;
  final IconData icon;
  final List<Color> colors;
  final Widget Function(AppState state) builder;
}

Color _c(int hex) => Color(0xFF000000 | hex);

List<Color> grad(int a, int b) => [_c(a), _c(b)];

void openApp(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}

class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key, required this.state});
  final AppState state;

  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  List<AppEntry> get _gridApps => [
        AppEntry('الاستوديو', Icons.photo_library_rounded, grad(0xF857A6, 0xFF585EE6), (s) => GalleryScreen(state: s)),
        AppEntry('الموسيقى', Icons.music_note_rounded, grad(0xFF416C, 0xF44183), (s) => MusicScreen(state: s)),
        AppEntry('الطقس', Icons.wb_sunny, grad(0x36D1DC, 0x5B86E5), (s) => WeatherScreen(state: s)),
        AppEntry('الساعة', Icons.watch_rounded, grad(0x232526, 0x414345), (s) => ClockScreen(state: s)),
        AppEntry('المنبه', Icons.alarm_rounded, grad(0xFD6585, 0xF04393), (s) => AlarmsScreen(state: s)),
        AppEntry('ساعة الإيقاف', Icons.speed_rounded, grad(0x02AAB0, 0x00CDAC), (s) => StopwatchScreen(state: s)),
        AppEntry('المؤقت', Icons.hourglass_bottom_rounded, grad(0x7F53AC, 0x647DEE), (s) => TimerScreen(state: s)),
        AppEntry('الحاسبة', Icons.calculate_rounded, grad(0xF7971E, 0xFFD200), (s) => CalculatorScreen(state: s)),
        AppEntry('الملاحظات', Icons.sticky_note_2_rounded, grad(0xF7971E, 0xFFF953C6), (s) => NotesScreen(state: s)),
        AppEntry('التقويم', Icons.calendar_month_rounded, grad(0xFA709A, 0xFEE140), (s) => CalendarScreen(state: s)),
        AppEntry('الخرائط', Icons.map_rounded, grad(0x11998E, 0x38EF7D), (s) => MapsScreen(state: s)),
        AppEntry('الملفات', Icons.folder_rounded, grad(0x2193B0, 0x6DD5ED), (s) => FilesScreen(state: s)),
        AppEntry('المصباح', Icons.flashlight_on_rounded, grad(0xF7971E, 0x8E2DE2), (s) => FlashlightScreen(state: s)),
        AppEntry('الإشعارات', Icons.notifications_rounded, grad(0xFC466B, 0x3F5EFB), (s) => NotificationsScreen(state: s)),
        AppEntry('الخلفيات', Icons.wallpaper_rounded, grad(0x8E2DE2, 0x4A00E0), (s) => WallpapersScreen(state: s)),
        AppEntry('ملفي', Icons.person_rounded, grad(0x654EA3, 0xEAAFC8), (s) => ProfileScreen(state: s)),
        AppEntry('قفل الشاشة', Icons.lock_rounded, grad(0x3C3B3F, 0x605C3C), (s) => LockScreen(state: s)),
        AppEntry('جهات الاتصال', Icons.contact_page_rounded, grad(0x0F9B8E, 0x5C258D), (s) => ContactsScreen(state: s)),
      ];

  List<AppEntry> get _dockApps => [
        AppEntry('الهاتف', Icons.call_rounded, grad(0x00B09B, 0x96C93D), (s) => PhoneScreen(state: s)),
        AppEntry('الرسائل', Icons.chat_bubble_rounded, grad(0x396AFC, 0xB465DA), (s) => MessagesScreen(state: s)),
        AppEntry('الكاميرا', Icons.camera_alt_rounded, grad(0x4B6CB7, 0x182848), (s) => CameraScreen(state: s)),
        AppEntry('المتصفح', Icons.public_rounded, grad(0x2193B0, 0x6DD5ED), (s) => BrowserScreen(state: s)),
      ];

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final wallpaper = kWallpapers[state.wallpaperIndex];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: wallpaper.colors,
                ),
              ),
            ),
          ),
          Positioned(right: -110, top: -60, child: GlowBlob(color: Colors.white, size: 320)),
          SafeArea(
            child: ListenableBuilder(
              listenable: state,
              builder: (context, _) {
                final now = DateTime.now();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatusBar(state: state, now: now),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'موبايلي',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                dateLabel(now),
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                              ),
                            ],
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => openApp(context, ProfileScreen(state: state)),
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.15),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                              ),
                              alignment: Alignment.center,
                              child: const Text('🧑🏻‍💻', style: TextStyle(fontSize: 24)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                      child: GestureDetector(
                        onTap: () => openApp(context, BrowserScreen(state: state)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.8)),
                              const SizedBox(width: 10),
                              Text(
                                'ابحث في موبايلي...',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 4,
                        padding: const EdgeInsets.fromLTRB(22, 26, 22, 8),
                        mainAxisSpacing: 20,
                        childAspectRatio: 0.86,
                        children: _gridApps.map((app) => _AppTile(entry: app, state: state)).toList(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (int i = 0; i < 3; i++)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: i == 0 ? 0.9 : 0.3),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.fromLTRB(22, 4, 22, 18),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _dockApps
                            .map((app) => GestureDetector(
                                  onTap: () => openApp(context, app.builder(state)),
                                  child: AppIconTile(icon: app.icon, colors: app.colors, size: 54, iconSize: 26),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AppTile extends StatelessWidget {
  const _AppTile({required this.entry, required this.state});
  final AppEntry entry;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openApp(context, entry.builder(state)),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AppIconTile(icon: entry.icon, colors: entry.colors),
          const SizedBox(height: 7),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.state, required this.now});
  final AppState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      child: Row(
        children: [
          Text(
            clockText(now),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const Spacer(),
          if (state.dnd) ...[
            const Icon(Icons.do_not_disturb_on_rounded, color: Colors.white, size: 15),
            const SizedBox(width: 7),
          ],
          if (state.airplane) ...[
            const Icon(Icons.airplanemode_active_rounded, color: Colors.white, size: 15),
          ] else ...[
            const Icon(Icons.signal_cellular_alt_rounded, color: Colors.white, size: 15),
            const SizedBox(width: 7),
            Icon(Icons.wifi_rounded, color: Colors.white.withValues(alpha: state.wifi ? 1 : 0.35), size: 15),
          ],
          const SizedBox(width: 7),
          const Icon(Icons.battery_full_rounded, color: Colors.white, size: 17),
          const SizedBox(width: 5),
          Text('${state.battery}%', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: 'الإشعارات',
      actions: [
        if (state.notifications.isNotEmpty)
          TextButton(onPressed: state.clearNotifs, child: const Text('مسح الكل')),
      ],
      body: state.notifications.isEmpty
          ? const EmptyState(emoji: '🔔', title: 'لا توجد إشعارات', subtitle: 'ستظهر الإشعارات الجديدة هنا')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: state.notifications.length,
              itemBuilder: (context, i) {
                final n = state.notifications[i];
                return Dismissible(
                  key: ValueKey(n.title + n.time),
                  direction: DismissDirection.startToEnd,
                  onDismissed: (_) => state.dismissNotif(n),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: scheme.error.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(Icons.delete_rounded, color: scheme.error),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: n.color.withValues(alpha: 0.18),
                            ),
                            child: Icon(n.icon, color: n.color, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(n.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                const SizedBox(height: 3),
                                Text(n.body, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                          Text(n.time, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
