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
import 'book_details_screen.dart';
import 'import_screen.dart';
import 'reader_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onSelectTab,
  });

  final AppState state;
  final ValueChanged<int> onSelectTab;

  static const List<String> _featuredIds = [
    'alf-layla',
    'kalila',
    'muqaddimah',
    'risala-fadlan',
    'hayy',
    'mutanabbi',
    'tawq',
    'zaman-yasmin',
  ];

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(state: state, bookId: book.id),
      ),
    );
  }

  void _playTrack(BuildContext context, AudioTrack track) {
    state.openAudioTrack(track);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AudioPlayerScreen(state: state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final featured = [
          for (final id in _featuredIds)
            if (state.bookById(id) != null) state.bookById(id)!,
        ];
        final picks = featured.isEmpty ? state.books.take(8).toList() : featured;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'مكتبة الأدب العربي',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w900,
                fontSize: 21,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'إضافة كتبي',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ImportScreen(state: state),
                    ),
                  );
                },
                icon: const Icon(Icons.library_add_outlined),
              ),
              IconButton(
                tooltip: 'البحث',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SearchScreen(state: state),
                    ),
                  );
                },
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 28),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _ContinueCard(
                      state: state,
                      onOpenLibrary: () => onSelectTab(1),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _StatsStrip(state: state),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SurfaceBox(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SearchScreen(state: state),
                          ),
                        );
                      },
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      radius: 16,
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'ابحث عن كتاب أو مؤلف أو موضوع...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SectionHeader(
                    title: 'تصفح التصنيفات',
                    actionLabel: 'المكتبة',
                    onAction: () => onSelectTab(1),
                  ),
                  SizedBox(
                    height: 104,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: BookCategory.values.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final category = BookCategory.values[index];
                        return SizedBox(
                          width: 150,
                          child: SurfaceBox(
                            radius: 18,
                            padding: const EdgeInsets.all(12),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              state.setLibraryCategory(category);
                              onSelectTab(1);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    MediaQuery.withClampedTextScaling(
                                      maxScaleFactor: 1.15,
                                      child: Text(
                                        category.emoji,
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      arNum(state.categoryCount(category)),
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(color: scheme.primary),
                                    ),
                                  ],
                                ),
                                Text(
                                  category.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SectionHeader(
                    title: 'مختارات لك',
                    actionLabel: 'عرض الكل',
                    onAction: () => onSelectTab(1),
                  ),
                  SizedBox(
                    height: 198,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: picks.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final book = picks[index];
                        return SizedBox(
                          width: 132,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              BookCover(book: book),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => _openBook(context, book),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  SectionHeader(
                    title: 'كتب صوتية',
                    actionLabel: 'المزيد',
                    onAction: () => onSelectTab(2),
                  ),
                  _AudioRow(
                    tracks: audiobooks.take(6).toList(),
                    state: state,
                    onTap: (track) => _playTrack(context, track),
                  ),
                  SectionHeader(
                    title: 'بودكاست',
                    actionLabel: 'المزيد',
                    onAction: () => onSelectTab(2),
                  ),
                  _AudioRow(
                    tracks: podcasts.take(6).toList(),
                    state: state,
                    onTap: (track) => _playTrack(context, track),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: SurfaceBox(
                      radius: 22,
                      padding: const EdgeInsets.all(18),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          Color.alphaBlend(
                            AppTheme.gold.withValues(alpha: 0.16),
                            scheme.surfaceContainer,
                          ),
                          scheme.surfaceContainer,
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: scheme.primary.withValues(alpha: 0.16),
                                ),
                                child: Icon(
                                  Icons.upload_file_rounded,
                                  color: scheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'أضف كتبك الخاصة',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'استورد ملفات PDF و EPUB و TXT بلا حدّ للحجم، واستمتع بقراءتها داخل مكتبتك.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ImportScreen(state: state),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.post_add_rounded),
                              label: const Text('أضف كتبك'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      'مكتبة الأدب العربي • إصدار تجريبي',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.state, required this.onOpenLibrary});

  final AppState state;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final book = state.lastReadBook;

    if (book == null) {
      return SurfaceBox(
        radius: 24,
        padding: const EdgeInsets.all(20),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color.alphaBlend(
              AppTheme.gold.withValues(alpha: 0.18),
              scheme.surfaceContainer,
            ),
            scheme.surfaceContainer,
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'مرحبًا بك في مكتبتك',
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'روائع من الأدب العربي، وكتب صوتية وبودكاست، وكتب تستوردها بنفسك — كل ذلك في مكان واحد.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onOpenLibrary,
              icon: const Icon(Icons.explore_rounded),
              label: const Text('استكشف المكتبة'),
            ),
          ],
        ),
      );
    }

    final palette = paletteFor(book.paletteIndex);
    final progress = state.progressFor(book.id);
    final completed = state.isCompleted(book.id);
    final percent = arDigits((progress * 100).round().toString());
    final label = completed
        ? 'إعادة القراءة'
        : (progress > 0 ? 'متابعة القراءة' : 'ابدأ القراءة');

    return SurfaceBox(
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover(book: book, width: 72, borderRadius: 12),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      completed
                          ? Icons.emoji_events_rounded
                          : Icons.chrome_reader_mode_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      completed ? 'كتاب مكتمل' : 'متابعة القراءة',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '٪$percent',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReaderScreen(
                          state: state,
                          bookId: book.id,
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: Icon(
                    completed
                        ? Icons.restart_alt_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(label),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = <(IconData, String, String)>[
      (
        Icons.auto_stories_rounded,
        arNum(state.totalBooks),
        'كتابًا',
      ),
      (
        Icons.headphones_rounded,
        arNum(state.totalAudioBooks + state.totalPodcasts),
        'عمل صوتي',
      ),
      (
        Icons.favorite_rounded,
        arNum(state.favoritesCount),
        'في المفضلة',
      ),
    ];
    return SurfaceBox(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.$1, size: 19, color: scheme.primary),
                  const SizedBox(height: 4),
                  Text(
                    item.$2,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    item.$3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AudioRow extends StatelessWidget {
  const _AudioRow({
    required this.tracks,
    required this.state,
    required this.onTap,
  });

  final List<AudioTrack> tracks;
  final AppState state;
  final ValueChanged<AudioTrack> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox(
      height: 232,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tracks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final track = tracks[index];
          final current = state.currentTrack?.id == track.id;
          return SizedBox(
            width: 142,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    AudioArtwork(
                      paletteIndex: track.paletteIndex,
                      emoji: track.emoji,
                      size: 142,
                      borderRadius: 20,
                    ),
                    if (current)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                state.isPlaying
                                    ? Icons.graphic_eq_rounded
                                    : Icons.pause_rounded,
                                size: 13,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 4),
                              MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.1,
                                child: Text(
                                  'قيد التشغيل',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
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
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 1),
                Text(
                  formatDurationLong(track.durationSeconds),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
