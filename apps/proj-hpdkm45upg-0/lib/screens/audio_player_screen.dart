import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';

class AudioPlayerScreen extends StatelessWidget {
  const AudioPlayerScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final track = state.currentTrack;
        if (track == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('المشغل الصوتي')),
            body: EmptyState(
              icon: Icons.headphones_rounded,
              title: 'لا يوجد شيء قيد التشغيل',
              message: 'اختر كتابًا صوتيًا أو حلقة بودكاست لتبدأ الاستماع.',
              actionLabel: 'العودة',
              actionIcon: Icons.arrow_back_rounded,
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final palette = paletteFor(track.paletteIndex);
        final duration = track.durationSeconds;
        final position = state.positionSeconds.clamp(0, duration);
        final fraction = duration <= 0 ? 0.0 : position / duration;
        final finished = duration > 0 && position >= duration - 1;
        final playing = state.isPlaying;
        final downloaded = state.isAudioDownloaded(track.id);
        final artSize = (MediaQuery.sizeOf(context).width * 0.62).clamp(150.0, 260.0);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(track.isPodcast ? 'بودكاست' : 'كتاب صوتي'),
            actions: [
              IconButton(
                tooltip: 'إيقاف التشغيل',
                onPressed: () {
                  state.stopAudio();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.stop_circle_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Stack(
            children: [
              Positioned(
                top: -160,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 420,
                      height: 420,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            palette.end.withValues(alpha: 0.42),
                            palette.end.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                children: [
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: palette.start.withValues(alpha: 0.55),
                            blurRadius: 36,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: AudioArtwork(
                        paletteIndex: track.paletteIndex,
                        emoji: track.emoji,
                        size: artSize,
                        borderRadius: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    track.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    track.byline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Slider(
                    value: position.toDouble().clamp(0.0, duration.toDouble()),
                    max: duration.toDouble(),
                    onChanged: (value) => state.seekAudio(value.round()),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        Text(
                          formatClock(position),
                          style: theme.textTheme.labelMedium,
                        ),
                        const Spacer(),
                        Text(
                          formatClock(duration),
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'رجوع ١٥ ثانية',
                        iconSize: 28,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(56, 56),
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          state.skipAudio(-15);
                        },
                        icon: const Icon(Icons.replay_10_rounded),
                      ),
                      const SizedBox(width: 22),
                      IconButton.filled(
                        tooltip: playing
                            ? 'إيقاف مؤقت'
                            : (finished ? 'إعادة من البداية' : 'تشغيل'),
                        iconSize: 42,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(78, 78),
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          state.toggleAudioPlay();
                        },
                        icon: Icon(
                          finished && !playing
                              ? Icons.replay_rounded
                              : (playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded),
                        ),
                      ),
                      const SizedBox(width: 22),
                      IconButton.filledTonal(
                        tooltip: 'تقديم ١٥ ثانية',
                        iconSize: 28,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(56, 56),
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          state.skipAudio(15);
                        },
                        icon: const Icon(Icons.forward_10_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          state.cycleAudioSpeed();
                        },
                        icon: const Icon(Icons.speed_rounded),
                        label: Text('السرعة ${_speedLabel(state.playbackSpeed)}'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          state.toggleAudioDownload(track.id);
                          HapticFeedback.selectionClick();
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  downloaded
                                      ? 'تمت إزالة المحتوى المحفوظ'
                                      : 'تم حفظه للاستماع دون إنترنت',
                                ),
                              ),
                            );
                        },
                        icon: Icon(
                          downloaded
                              ? Icons.download_done_rounded
                              : Icons.download_for_offline_outlined,
                        ),
                        label: Text(
                          downloaded ? 'محفوظ دون إنترنت' : 'حفظ للاستماع دون إنترنت',
                        ),
                      ),
                    ],
                  ),
                  if (fraction > 0.005 && !finished) ...[
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (track.description.isNotEmpty)
                    SurfaceBox(
                      color: scheme.surfaceContainerLow,
                      child: Text(
                        track.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          track.isPodcast ? 'فقرات الحلقة' : 'فصول الكتاب الصوتي',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${arNum(track.chapters.length)} فصول',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < track.chapters.length; i++)
                    _ChapterTile(
                      index: i,
                      chapter: track.chapters[i],
                      isLast: i == track.chapters.length - 1,
                      nextStart: i + 1 < track.chapters.length
                          ? track.chapters[i + 1].startSeconds
                          : duration,
                      position: position,
                      playing: playing,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        state.seekAudio(track.chapters[i].startSeconds);
                        if (!state.isPlaying) state.toggleAudioPlay();
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _speedLabel(double speed) {
    if (speed == 1.0) return '١×';
    final raw = speed.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '');
    final trimmed = raw.endsWith('.') ? raw.substring(0, raw.length - 1) : raw;
    return '${arDigits(trimmed.replaceAll('.', '٫'))}×';
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.index,
    required this.chapter,
    required this.isLast,
    required this.nextStart,
    required this.position,
    required this.playing,
    required this.onTap,
  });

  final int index;
  final AudioChapter chapter;
  final bool isLast;
  final int nextStart;
  final int position;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = position >= chapter.startSeconds &&
        (isLast ? position <= nextStart + 1 : position < nextStart);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: active
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                  ),
                  child: Text(
                    arNum(index + 1),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: active ? scheme.onPrimary : scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        chapter.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: active ? scheme.primary : scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'من ${formatClock(chapter.startSeconds)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (active)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Icon(
                      playing
                          ? Icons.graphic_eq_rounded
                          : Icons.play_circle_outline_rounded,
                      color: scheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
