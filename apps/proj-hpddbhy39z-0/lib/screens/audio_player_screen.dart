import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../theme.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';

const Color _ink = Color(0xFFF7F0E4);
const Color _muted = Color(0xFFC4BBAA);
const Color _darkInk = Color(0xFF1E1608);

class AudioPlayerScreen extends StatelessWidget {
  const AudioPlayerScreen({super.key});

  void _toggleDownload(BuildContext context, Book book) {
    final library = LibraryScope.read(context);
    final added = library.toggleDownload(book.id);
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'تم حفظ «${book.title}» للاستماع دون اتصال.'
                : 'تمت إزالة «${book.title}» من المحمّل.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final audio = AudioScope.of(context);
    final library = LibraryScope.of(context);
    final book = audio.book;

    if (book == null || audio.currentEpisode == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('المشغّل')),
        body: EmptyState(
          icon: Icons.headphones_rounded,
          title: 'لا يوجد ما يُستمع إليه الآن',
          message: 'اختر كتابًا صوتيًا أو بودكاست من المكتبة لتبدأ جلسة الاستماع.',
          actionLabel: 'تصفح الاستماع',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    final palette = coverPalettes[book.coverStyle % coverPalettes.length];
    final accent = palette.accent;
    final episode = audio.currentEpisode!;
    final episodeIndex = audio.episodeIndex;
    final episodeDuration = audio.currentDuration;
    final position = audio.position.clamp(0.0, episodeDuration).toDouble();
    final remaining = (episodeDuration - position).clamp(0.0, episodeDuration);
    final favorite = library.isFavorite(book.id);
    final downloaded = library.isDownloaded(book.id);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF07070A),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(palette.start, Colors.black, 0.2)!,
              Color.lerp(palette.end, const Color(0xFF07070A), 0.62)!,
              const Color(0xFF07070A),
            ],
            stops: const [0, 0.44, 1],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'رجوع',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _ink,
                        size: 30,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'يُستمع الآن',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            book.kind == BookKind.podcast
                                ? 'بودكاست • ${book.author}'
                                : 'كتاب صوتي • ${book.author}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: _muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: favorite
                          ? 'إزالة من المفضلة'
                          : 'إضافة إلى المفضلة',
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        library.toggleFavorite(book.id);
                      },
                      icon: Icon(
                        favorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: favorite ? palette.accent : _ink,
                      ),
                    ),
                    IconButton(
                      tooltip: downloaded
                          ? 'إزالة من المحمّل'
                          : 'تحميل للاستماع دون اتصال',
                      onPressed: () => _toggleDownload(context, book),
                      icon: Icon(
                        downloaded
                            ? Icons.offline_pin_rounded
                            : Icons.download_for_offline_outlined,
                        color: downloaded ? accent : _ink,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 260,
                                  height: 260,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        palette.accent.withValues(alpha: 0.22),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: BookCover(
                                    book: book,
                                    width: 190,
                                    radius: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            book.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: _ink,
                                  fontWeight: FontWeight.w800,
                                  height: 1.35,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            book.narrator ?? book.author,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: _muted,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 18),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Text(
                                'الحلقة ${arDigits(episodeIndex + 1)} من ${arDigits(book.chapters.length)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            episode.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: _ink,
                                  fontWeight: FontWeight.w800,
                                  height: 1.4,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            episode.body,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: _muted,
                                  height: 1.7,
                                ),
                          ),
                          const SizedBox(height: 16),
                          SliderTheme(
                            data: SliderThemeData(
                              activeTrackColor: accent,
                              inactiveTrackColor:
                                  Colors.white.withValues(alpha: 0.16),
                              thumbColor: accent,
                              overlayColor: accent.withValues(alpha: 0.16),
                              trackHeight: 5,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 7,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 18,
                              ),
                            ),
                            child: Slider(
                              value: position,
                              max: episodeDuration,
                              onChanged: (value) {
                                audio.seekToFraction(value / episodeDuration);
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              children: [
                                Text(
                                  formatClock(position),
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '-${formatClock(remaining)}',
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _PlayerIconButton(
                                tooltip: 'الحلقة السابقة',
                                icon: Icons.skip_previous_rounded,
                                onPressed: audio.previousEpisode,
                              ),
                              _PlayerIconButton(
                                tooltip: 'رجوع ١٠ ثوانٍ',
                                icon: Icons.replay_10_rounded,
                                onPressed: () => audio.seekRelative(-10),
                              ),
                              _PlayPauseButton(
                                playing: audio.isPlaying,
                                color: accent,
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  audio.togglePlay();
                                },
                              ),
                              _PlayerIconButton(
                                tooltip: 'تقديم ١٠ ثوانٍ',
                                icon: Icons.forward_10_rounded,
                                onPressed: () => audio.seekRelative(10),
                              ),
                              _PlayerIconButton(
                                tooltip: 'الحلقة التالية',
                                icon: Icons.skip_next_rounded,
                                onPressed: audio.hasNext
                                    ? audio.nextEpisode
                                    : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.speed_rounded,
                                    size: 18,
                                    color: _muted,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'سرعة التشغيل',
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final speed in const [
                                    0.75,
                                    1.0,
                                    1.25,
                                    1.5,
                                    2.0,
                                  ])
                                    _SpeedChip(
                                      speed: speed,
                                      selected: audio.speed == speed,
                                      accent: accent,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        audio.setSpeed(speed);
                                      },
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'الحلقات',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: _ink,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                              Text(
                                '${arDigits(book.chapters.length)} حلقات',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: _muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.055),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (var i = 0;
                                    i < book.chapters.length;
                                    i++) ...[
                                  if (i > 0)
                                    Divider(
                                      height: 1,
                                      color: Colors.white.withValues(
                                        alpha: 0.07,
                                      ),
                                    ),
                                  _EpisodeTile(
                                    index: i,
                                    chapter: book.chapters[i],
                                    current: i == episodeIndex,
                                    passed: i < episodeIndex,
                                    accent: accent,
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      audio.playEpisode(i);
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _ink,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.06),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            onPressed: () => _toggleDownload(context, book),
                            icon: Icon(
                              downloaded
                                  ? Icons.offline_pin_rounded
                                  : Icons.download_for_offline_outlined,
                              color: downloaded ? accent : _ink,
                            ),
                            label: Text(
                              downloaded
                                  ? 'محفوظ للاستماع دون اتصال'
                                  : 'تحميل للاستماع دون اتصال',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerIconButton extends StatelessWidget {
  const _PlayerIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 30,
      color: _ink,
      disabledColor: _ink.withValues(alpha: 0.28),
      icon: Icon(icon),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({
    required this.playing,
    required this.color,
    required this.onPressed,
  });

  final bool playing;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: playing ? 'إيقاف مؤقت' : 'تشغيل',
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 10,
        shadowColor: color.withValues(alpha: 0.55),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 76,
            height: 76,
            child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: _darkInk,
              size: 44,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
    required this.speed,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final double speed;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = speed == 1.0
        ? 'عادي'
        : '${arDigits(speed.toString().replaceAll('.0', '').replaceAll('.', '٫'))}×';
    return Material(
      color: selected ? accent : Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? _darkInk : _ink,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({
    required this.index,
    required this.chapter,
    required this.current,
    required this.passed,
    required this.accent,
    required this.onTap,
  });

  final int index;
  final BookChapter chapter;
  final bool current;
  final bool passed;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: current
          ? accent.withValues(alpha: 0.12)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current
                      ? accent
                      : Colors.white.withValues(alpha: 0.08),
                ),
                child: current
                    ? const Icon(
                        Icons.graphic_eq_rounded,
                        color: _darkInk,
                        size: 22,
                      )
                    : passed
                        ? const Icon(
                            Icons.check_rounded,
                            color: _muted,
                            size: 20,
                          )
                        : Text(
                            arDigits(index + 1),
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: current ? accent : _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      chapter.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatListenLength(chapter.seconds),
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
