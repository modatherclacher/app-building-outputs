import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/audio_controller.dart';
import '../state/scopes.dart';
import '../theme.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';
import 'book_details_screen.dart';
import 'search_screen.dart';

enum _AudioFilter { all, audiobooks, podcasts }

class AudioTab extends StatefulWidget {
  const AudioTab({super.key});

  @override
  State<AudioTab> createState() => _AudioTabState();
}

class _AudioTabState extends State<AudioTab> {
  _AudioFilter _filter = _AudioFilter.all;

  void _play(BuildContext context, Book book) {
    final audio = AudioScope.read(context);
    audio.playBook(book);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AudioPlayerScreen()),
    );
  }

  void _openDetails(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final audio = AudioScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final List<Book> items;
    switch (_filter) {
      case _AudioFilter.all:
        items = controller.books.where((book) => book.isAudio).toList();
      case _AudioFilter.audiobooks:
        items = controller.audioBooks;
      case _AudioFilter.podcasts:
        items = controller.podcasts;
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            titleSpacing: 20,
            backgroundColor: theme.scaffoldBackgroundColor,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'استمع',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'كتب صوتية وبودكاست عربي مختار',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'ابحث في الصوتيات',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SearchScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          if (audio.hasBook && audio.book != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                child: _NowPlayingBanner(audio: audio),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip(_AudioFilter.all, 'الكل'),
                    _filterChip(_AudioFilter.audiobooks, 'كتب صوتية'),
                    _filterChip(_AudioFilter.podcasts, 'بودكاست'),
                  ],
                ),
              ),
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.headphones_rounded,
                title: 'لا يوجد محتوى صوتي هنا بعد',
                message: 'جرّب عرض كل الصوتيات أو عد لاحقًا بعد إضافة أعمال جديدة.',
                actionLabel: 'عرض كل الصوتيات',
                onAction: () => setState(() => _filter = _AudioFilter.all),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index.isOdd) return const SizedBox(height: 10);
                    final book = items[index ~/ 2];
                    final current = audio.book?.id == book.id;
                    return _AudioLibraryTile(
                      book: book,
                      isCurrent: current,
                      isPlaying: current && audio.isPlaying,
                      onPlay: () => _play(context, book),
                      onDetails: () => _openDetails(context, book),
                    );
                  },
                  childCount: items.isEmpty ? 0 : items.length * 2 - 1,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _filterChip(_AudioFilter filter, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == filter,
        onSelected: (_) => setState(() => _filter = filter),
      ),
    );
  }
}

class _NowPlayingBanner extends StatelessWidget {
  const _NowPlayingBanner({required this.audio});

  final AudioController audio;

  @override
  Widget build(BuildContext context) {
    final book = audio.book;
    final episode = audio.currentEpisode;
    if (book == null || episode == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final palette = coverPalettes[book.coverStyle % coverPalettes.length];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color.lerp(palette.start, Colors.black, 0.06)!,
                Color.lerp(palette.end, Colors.black, 0.3)!,
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AudioPlayerScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  BookCover(
                    book: book,
                    width: 60,
                    height: 84,
                    radius: 13,
                    showShadow: false,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              audio.isPlaying
                                  ? Icons.graphic_eq_rounded
                                  : Icons.pause_circle_outline_rounded,
                              size: 15,
                              color: palette.accent,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                audio.isPlaying
                                    ? 'يُستمع الآن'
                                    : 'متوقف مؤقتًا',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: palette.accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          episode.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.68),
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: audio.overallPercent,
                            minHeight: 4,
                            color: palette.accent,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: audio.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      audio.togglePlay();
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: palette.accent,
                      foregroundColor: const Color(0xFF1F1608),
                    ),
                    icon: Icon(
                      audio.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 27,
                    ),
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

class _AudioLibraryTile extends StatelessWidget {
  const _AudioLibraryTile({
    required this.book,
    required this.isCurrent,
    required this.isPlaying,
    required this.onPlay,
    required this.onDetails,
  });

  final Book book;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = coverPalettes[book.coverStyle % coverPalettes.length];
    final isPodcast = book.kind == BookKind.podcast;

    return Material(
      color: isCurrent
          ? colors.primaryContainer.withValues(alpha: 0.38)
          : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPlay,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isCurrent
                  ? colors.primary.withValues(alpha: 0.48)
                  : colors.outlineVariant,
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BookCover(
                book: book,
                width: 58,
                height: 82,
                radius: 12,
                showShadow: false,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isPodcast
                              ? Icons.podcasts_rounded
                              : Icons.headphones_rounded,
                          size: 13,
                          color: palette.accent,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            isPodcast ? 'بودكاست' : 'كتاب صوتي',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 6),
                          Icon(
                            isPlaying
                                ? Icons.graphic_eq_rounded
                                : Icons.pause_rounded,
                            size: 14,
                            color: colors.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${formatListenLength(book.listenSeconds)} • ${arDigits(book.chapters.length)} حلقات',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: isPlaying ? 'إيقاف مؤقت' : 'استمع الآن',
                onPressed: onPlay,
                style: IconButton.styleFrom(
                  backgroundColor: isCurrent
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  foregroundColor:
                      isCurrent ? colors.onPrimary : colors.onSurface,
                ),
                icon: Icon(
                  isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 24,
                ),
              ),
              IconButton(
                tooltip: 'تفاصيل العمل',
                onPressed: onDetails,
                icon: Icon(
                  Icons.info_outline_rounded,
                  size: 22,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
