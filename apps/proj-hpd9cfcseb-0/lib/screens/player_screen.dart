import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../scope.dart';
import '../store.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key, required this.trackId});

  final String trackId;

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final track = store.trackById(trackId);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (track == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('الاستماع')),
        body: EmptyState(
          icon: Icons.headphones_outlined,
          title: 'التسجيل غير متاح',
          message: 'لم نعثر على هذا التسجيل في مكتبتك الصوتية.',
          actionLabel: 'العودة',
          onAction: () => Navigator.of(context).pop(),
        ),
      );
    }

    final isCurrent = store.currentTrack?.id == track.id;
    final isPlaying = isCurrent && store.isPlaying;
    final position = store.audioPositionFor(track);
    final total = store.audioTotal(track);
    final progress = store.audioProgress(track);
    final downloaded = store.isAudioDownloaded(track.id);
    final completed = store.isAudioCompleted(track.id);
    final currentChapter = isCurrent ? store.chapterIndexFor(track) : 0;
    final hasChapters = track.chapters.length > 1;

    void playPause() {
      HapticFeedback.selectionClick();
      if (!isCurrent) {
        store.playTrack(track);
      } else {
        store.togglePlayPause();
      }
    }

    void seekToFraction(double value) {
      if (!isCurrent) store.playTrack(track);
      store.seekAudio(
        Duration(milliseconds: (value * total.inMilliseconds).round()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(track.isPodcast ? 'بودكاست' : 'كتاب صوتي'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 232,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 34,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: CoverArt(
                    title: track.title,
                    author: track.author,
                    label: track.isPodcast ? 'بودكاست' : 'كتاب صوتي',
                    colors: track.coverColors,
                    seed: track.id,
                    radius: 22,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Text(
                track.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                track.author,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                track.isPodcast
                    ? 'بودكاست • حلقة كاملة'
                    : 'كتاب صوتي • ${arabicDigits(track.chapters.length)} فصول',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                track.description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (completed && !isPlaying) ...[
                const SizedBox(height: 14),
                Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 18, color: scheme.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'أتممت الاستماع إلى هذه المادة',
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Slider(
                value: progress,
                onChanged: seekToFraction,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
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
              const SizedBox(height: 14),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'رجوع ١٠ ثوانٍ',
                      onPressed: () {
                        if (!isCurrent) store.playTrack(track);
                        store.skipAudio(-10);
                        HapticFeedback.selectionClick();
                      },
                      icon: const Icon(Icons.replay_10_rounded),
                    ),
                    const SizedBox(width: 18),
                    IconButton.filled(
                      tooltip: isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                      onPressed: playPause,
                      iconSize: 38,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(72, 72),
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                      ),
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                    const SizedBox(width: 18),
                    IconButton.filledTonal(
                      tooltip: 'تقدّم ١٠ ثوانٍ',
                      onPressed: () {
                        if (!isCurrent) store.playTrack(track);
                        store.skipAudio(10);
                        HapticFeedback.selectionClick();
                      },
                      icon: const Icon(Icons.forward_10_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Text('سرعة الاستماع', style: theme.textTheme.titleSmall),
                  const Spacer(),
                  Text(
                    '${_formatSpeed(store.audioSpeed)}×',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final speed in const [0.75, 1.0, 1.25, 1.5, 2.0])
                    ChoiceChip(
                      label: Text('${_formatSpeed(speed)}×'),
                      selected: (store.audioSpeed - speed).abs() < 0.01,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        store.setAudioSpeed(speed);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final added = store.toggleAudioDownload(track.id);
                    HapticFeedback.selectionClick();
                    showAppSnack(
                      context,
                      added
                          ? 'أُضيف التسجيل إلى المحفوظات دون اتصال'
                          : 'أُزيل التسجيل من المحفوظات',
                    );
                  },
                  icon: Icon(
                    downloaded
                        ? Icons.offline_pin_rounded
                        : Icons.download_for_offline_outlined,
                  ),
                  label: Text(
                    downloaded
                        ? 'محفوظ للاستماع دون اتصال'
                        : 'احفظ للاستماع دون اتصال',
                  ),
                ),
              ),
              if (hasChapters) ...[
                const SizedBox(height: 26),
                Text('الفصول', style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (var i = 0; i < track.chapters.length; i++) ...[
                  _ChapterTile(
                    index: i,
                    title: track.chapters[i],
                    duration: store.chapterStart(track, i + 1) -
                        store.chapterStart(track, i),
                    active: isCurrent && i == currentChapter,
                    playing: isPlaying,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      if (!isCurrent) store.playTrack(track);
                      store.seekAudio(store.chapterStart(track, i));
                    },
                  ),
                  if (i != track.chapters.length - 1) const SizedBox(height: 8),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatSpeed(double speed) {
    if ((speed - speed.roundToDouble()).abs() < 0.001) {
      return arabicDigits(speed.round());
    }
    return arabicDigits(
        speed.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), ''));
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.index,
    required this.title,
    required this.duration,
    required this.active,
    required this.playing,
    required this.onTap,
  });

  final int index;
  final String title;
  final Duration duration;
  final bool active;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: active
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      active ? scheme.primary : scheme.surfaceContainerHighest,
                ),
                alignment: Alignment.center,
                child: active && playing
                    ? Icon(Icons.graphic_eq_rounded,
                        size: 19, color: scheme.onPrimary)
                    : Text(
                        arabicDigits(index + 1),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: active
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: active ? scheme.primary : null,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatDuration(duration),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
