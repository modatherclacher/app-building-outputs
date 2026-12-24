import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';
import 'audio_screen.dart';
import 'celebration_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'settings_screen.dart';
import 'shelves_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.state});

  final AppState state;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted) return;
    final state = widget.state;
    if (!state.audioJustCompleted) return;
    final track = state.currentTrack;
    state.clearAudioJustCompleted();
    if (track == null) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => CelebrationScreen(state: state, audioTrack: track),
      ),
    );
  }

  void _goTo(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final track = state.currentTrack;
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              HomeScreen(state: state, onSelectTab: _goTo),
              LibraryScreen(state: state),
              AudioScreen(state: state),
              ShelvesScreen(state: state, onOpenLibrary: () => _goTo(1)),
              SettingsScreen(state: state),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (track != null) _MiniPlayer(state: state, track: track),
              NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: _goTo,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'الرئيسية',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.auto_stories_outlined),
                    selectedIcon: Icon(Icons.auto_stories_rounded),
                    label: 'المكتبة',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.headphones_outlined),
                    selectedIcon: Icon(Icons.headphones_rounded),
                    label: 'الصوتيات',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.collections_bookmark_outlined),
                    selectedIcon: Icon(Icons.collections_bookmark_rounded),
                    label: 'رفوفي',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.settings_outlined),
                    selectedIcon: Icon(Icons.settings_rounded),
                    label: 'الإعدادات',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer({required this.state, required this.track});

  final AppState state;
  final AudioTrack track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = state.audioFraction(track);
    final finished = state.isAudioFinished(track);
    final playing = state.isPlaying;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: SurfaceBox(
        radius: 18,
        padding: EdgeInsets.zero,
        color: scheme.surfaceContainerHigh,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AudioPlayerScreen(state: state),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 2, 8),
              child: Row(
                children: [
                  AudioArtwork(
                    paletteIndex: track.paletteIndex,
                    emoji: track.emoji,
                    size: 44,
                    borderRadius: 12,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          track.shortByline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: fraction,
                            minHeight: 3,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: playing
                        ? 'إيقاف مؤقت'
                        : (finished ? 'إعادة من البداية' : 'تشغيل'),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      state.toggleAudioPlay();
                    },
                    icon: Icon(
                      finished && !playing
                          ? Icons.replay_rounded
                          : (playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded),
                      color: scheme.primary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق المشغل',
                    visualDensity: VisualDensity.compact,
                    onPressed: state.stopAudio,
                    icon: const Icon(Icons.close_rounded, size: 20),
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
