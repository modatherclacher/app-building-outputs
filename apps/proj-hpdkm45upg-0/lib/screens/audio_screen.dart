import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/audio_data.dart';
import '../format.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';

class AudioScreen extends StatelessWidget {
  const AudioScreen({super.key, required this.state});

  final AppState state;

  void _openPlayer(BuildContext context, AudioTrack track) {
    HapticFeedback.selectionClick();
    state.openAudioTrack(track);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AudioPlayerScreen(state: state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الاستماع'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'كتب صوتية'),
              Tab(text: 'بودكاست'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: AnimatedBuilder(
              animation: state,
              builder: (context, _) {
                return TabBarView(
                  children: [
                    _AudiobooksTab(state: state, onOpenPlayer: _openPlayer),
                    _PodcastsTab(state: state, onOpenPlayer: _openPlayer),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _AudiobooksTab extends StatelessWidget {
  const _AudiobooksTab({required this.state, required this.onOpenPlayer});

  final AppState state;
  final void Function(BuildContext context, AudioTrack track) onOpenPlayer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = state.currentTrack;
    final featured =
        (current != null && !current.isPodcast) ? current : audiobooks.first;
    final isFeaturedCurrent = current?.id == featured.id;
    final playing = isFeaturedCurrent && state.isPlaying;
    final palette = paletteFor(featured.paletteIndex);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        SurfaceBox(
          radius: 24,
          padding: const EdgeInsets.all(16),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.alphaBlend(
                palette.end.withValues(alpha: 0.24),
                scheme.surfaceContainer,
              ),
              scheme.surfaceContainer,
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AudioArtwork(
                    paletteIndex: featured.paletteIndex,
                    emoji: featured.emoji,
                    size: 96,
                    borderRadius: 20,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              playing
                                  ? Icons.graphic_eq_rounded
                                  : Icons.auto_awesome_rounded,
                              size: 15,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                isFeaturedCurrent ? 'قيد التشغيل' : 'مختار لك',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          featured.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          featured.byline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${formatDurationLong(featured.durationSeconds)} • ${arNum(featured.chapters.length)} فصول',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (state.audioFraction(featured) > 0.005) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: state.audioFraction(featured),
                    minHeight: 4,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  if (playing) {
                    state.toggleAudioPlay();
                  } else {
                    state.openAudioTrack(featured);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AudioPlayerScreen(state: state),
                      ),
                    );
                  }
                },
                icon: Icon(
                  playing
                      ? Icons.pause_rounded
                      : (isFeaturedCurrent
                          ? Icons.play_arrow_rounded
                          : Icons.headphones_rounded),
                ),
                label: Text(
                  playing
                      ? 'إيقاف مؤقت'
                      : (isFeaturedCurrent ? 'متابعة الاستماع' : 'استمع الآن'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text('كل الكتب الصوتية', style: theme.textTheme.titleMedium),
            ),
            Text(
              '${arNum(audiobooks.length)} كتابًا',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final track in audiobooks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AudioTrackTile(
              track: track,
              fraction: state.audioFraction(track),
              isFinished: state.isAudioFinished(track),
              isCurrent: state.currentTrack?.id == track.id,
              isPlaying: state.isPlaying,
              onTap: () => onOpenPlayer(context, track),
            ),
          ),
        const _PlaybackNote(),
      ],
    );
  }
}

class _PodcastsTab extends StatelessWidget {
  const _PodcastsTab({required this.state, required this.onOpenPlayer});

  final AppState state;
  final void Function(BuildContext context, AudioTrack track) onOpenPlayer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        SurfaceBox(
          radius: 24,
          padding: const EdgeInsets.all(16),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.alphaBlend(
                scheme.secondary.withValues(alpha: 0.16),
                scheme.surfaceContainer,
              ),
              scheme.surfaceContainer,
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.secondary.withValues(alpha: 0.18),
                ),
                child: Icon(Icons.podcasts_rounded, color: scheme.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('بودكاست المكتبة', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'حلقات قصيرة وهادئة في الأدب والكتب والقراءة، من إعداد فريق التحرير. اختر حلقة وابدأ الاستماع.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text('الحلقات', style: theme.textTheme.titleMedium),
            ),
            Text(
              '${arNum(podcasts.length)} حلقات',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final track in podcasts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AudioTrackTile(
              track: track,
              fraction: state.audioFraction(track),
              isFinished: state.isAudioFinished(track),
              isCurrent: state.currentTrack?.id == track.id,
              isPlaying: state.isPlaying,
              onTap: () => onOpenPlayer(context, track),
            ),
          ),
        const _PlaybackNote(),
      ],
    );
  }
}

class _PlaybackNote extends StatelessWidget {
  const _PlaybackNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 15,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'المشغل الصوتي تجريبي في هذه النسخة: يحاكي مدة التشغيل والفصول والتقدّم دون ملفات صوتية حقيقية أو اتصال بالإنترنت.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
