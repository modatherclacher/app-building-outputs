import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'player_screen.dart';

class ListenScreen extends StatefulWidget {
  const ListenScreen({super.key});

  @override
  State<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends State<ListenScreen> {
  AudioKind _kind = AudioKind.audiobook;

  void _openTrack(AudioTrack track) {
    final store = LibraryScope.read(context);
    HapticFeedback.selectionClick();
    if (store.currentTrack?.id != track.id) {
      store.playTrack(track);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerScreen(trackId: track.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final theme = Theme.of(context);
    final tracks = _kind == AudioKind.audiobook
        ? store.audiobookTracks
        : store.podcastTracks;
    final current = store.currentTrack;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('استمع')),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: current == null
                  ? _ListenIntro(
                      onStart: () {
                        if (store.audiobookTracks.isNotEmpty) {
                          _openTrack(store.audiobookTracks.first);
                        }
                      },
                    )
                  : _NowPlayingCard(
                      track: current,
                      onOpen: () => _openTrack(current),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
              child: SegmentedButton<AudioKind>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<AudioKind>(
                    value: AudioKind.audiobook,
                    icon: Icon(Icons.menu_book_rounded),
                    label: Text('كتب صوتية'),
                  ),
                  ButtonSegment<AudioKind>(
                    value: AudioKind.podcast,
                    icon: Icon(Icons.podcasts_rounded),
                    label: Text('بودكاست'),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  HapticFeedback.selectionClick();
                  setState(() => _kind = selection.first);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionHeader(
              title:
                  _kind == AudioKind.audiobook ? 'كتب صوتية' : 'بودكاست عربي',
              subtitle: _kind == AudioKind.audiobook
                  ? 'مختارات من كلاسيكيات المكتبة، استمع إليها على مهل'
                  : 'حكايات وقراءات وأفكار ثقافية من أصوات عربية',
            ),
          ),
          if (tracks.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'لا توجد تسجيلات في هذا القسم بعد.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final track = tracks[index];
                    final isCurrent = current?.id == track.id;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == tracks.length - 1 ? 0 : 10,
                      ),
                      child: _TrackCard(
                        track: track,
                        isCurrent: isCurrent,
                        isPlaying: isCurrent && store.isPlaying,
                        onOpen: () => _openTrack(track),
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          if (isCurrent) {
                            store.togglePlayPause();
                          } else {
                            _openTrack(track);
                          }
                        },
                      ),
                    );
                  },
                  childCount: tracks.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ListenIntro extends StatelessWidget {
  const _ListenIntro({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer.withValues(alpha: 0.8),
            scheme.surfaceContainerHigh,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.headphones_rounded,
                  color: scheme.onPrimary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('استمع إلى المكتبة',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'كتب صوتية وبودكاست عربي في مكان واحد، مع تحكم كامل في السرعة والفصول.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('ابدأ بأول كتاب صوتي'),
          ),
        ],
      ),
    );
  }
}

class _NowPlayingCard extends StatelessWidget {
  const _NowPlayingCard({required this.track, required this.onOpen});

  final AudioTrack track;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.audioTotal(track);
    final position = store.audioPositionFor(track);
    final progress = store.audioProgress(track);

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 68,
                    child: CoverArt(
                      title: track.title,
                      author: track.author,
                      label: track.isPodcast ? 'بودكاست' : 'كتاب صوتي',
                      colors: track.coverColors,
                      seed: track.id,
                      radius: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.graphic_eq_rounded,
                              size: 18,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                store.isPlaying
                                    ? 'يُستمع الآن'
                                    : 'متابعة الاستماع',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          track.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          track.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: store.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      store.togglePlayPause();
                    },
                    icon: Icon(
                      store.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Slider(
                value: progress,
                onChanged: (value) {
                  store.seekAudio(
                    Duration(
                        milliseconds: (value * total.inMilliseconds).round()),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Text(
                      formatDuration(position),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatDuration(total),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.isCurrent,
    required this.isPlaying,
    required this.onOpen,
    required this.onToggle,
  });

  final AudioTrack track;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = formatDuration(Duration(seconds: track.durationSeconds));
    final meta = track.isPodcast
        ? 'حلقة بودكاست • $duration'
        : '${arabicDigits(track.chapters.length)} فصول • $duration';

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 58,
                child: CoverArt(
                  title: track.title,
                  author: track.author,
                  label: track.isPodcast ? 'بودكاست' : 'كتاب صوتي',
                  colors: track.coverColors,
                  seed: track.id,
                  radius: 10,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      track.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: isCurrent && isPlaying ? 'إيقاف مؤقت' : 'استمع الآن',
                onPressed: onToggle,
                icon: Icon(
                  isCurrent && isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
