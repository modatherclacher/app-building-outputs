import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../theme.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';
import 'book_details_screen.dart';
import 'browse_screen.dart';
import 'downloads_screen.dart';
import 'import_sheet.dart';
import 'reader_screen.dart';
import 'search_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  void _openReader(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(bookId: book.id),
      ),
    );
  }

  void _openAudio(BuildContext context, Book book) {
    final audio = AudioScope.read(context);
    audio.playBook(book);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AudioPlayerScreen()),
    );
  }

  Future<void> _openImport(BuildContext context) async {
    final book = await showImportSheet(context);
    if (book == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('تمت إضافة «${book.title}» إلى مكتبتك.')),
      );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  void _browse(
    BuildContext context, {
    LibraryCategory? category,
    BookKind? kind,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BrowseScreen(
          initialCategory: category,
          initialKind: kind,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final continueList = controller.continueReading;
    final recommended = controller.recommended;
    final popular = controller.popular;
    final audioBooks = controller.audioBooks;
    final podcasts = controller.podcasts;

    final continueBook = continueList.isEmpty ? null : continueList.first;
    final heroBook = continueBook ??
        (recommended.isNotEmpty
            ? recommended.first
            : (controller.textBooks.isNotEmpty
                ? controller.textBooks.first
                : null));
    final heroProgress =
        heroBook == null ? 0.0 : controller.progressPercent(heroBook.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            titleSpacing: 20,
            backgroundColor: theme.scaffoldBackgroundColor,
            title: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.primary, const Color(0xFFB87B2A)],
                    ),
                  ),
                  child: Icon(
                    Icons.auto_stories_rounded,
                    color: colors.onPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'مكتبة الأدب العربي',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        controller.greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'البحث المتقدم',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SearchScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                tooltip: 'إضافة كتاب من ملف',
                onPressed: () => _openImport(context),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
              IconButton(
                tooltip: 'الكتب المحمّلة',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DownloadsScreen(),
                    ),
                  );
                },
                icon: Badge.count(
                  count: controller.downloadedBooks.length,
                  isLabelVisible: controller.downloadedBooks.isNotEmpty,
                  backgroundColor: colors.primary,
                  textColor: colors.onPrimary,
                  child: const Icon(Icons.download_for_offline_outlined),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                if (heroBook != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _ContinueHero(
                      book: heroBook,
                      progress: heroProgress,
                      isContinue: continueBook != null,
                      lastReadAt: continueBook == null
                          ? null
                          : controller.progressFor(heroBook.id)?.updatedAt,
                      onTap: () {
                        if (heroBook.isAudio) {
                          _openAudio(context, heroBook);
                        } else {
                          _openReader(context, heroBook);
                        }
                      },
                    ),
                  ),
                const SizedBox(height: 26),
                const SectionHeader(
                  title: 'تصنيفات المكتبة',
                  subtitle: 'اختر مزاجك وابدأ التصفح',
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      for (final category in LibraryCategory.values)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ActionChip(
                            avatar: Text(
                              category.emoji,
                              style: const TextStyle(fontSize: 15),
                              textDirection: TextDirection.ltr,
                            ),
                            label: Text(category.label),
                            onPressed: () =>
                                _browse(context, category: category),
                          ),
                        ),
                    ],
                  ),
                ),
                if (recommended.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'مختارات لك',
                    subtitle: 'كتب كاملة اخترناها بعناية',
                    actionLabel: 'عرض الكل',
                    onAction: () => _browse(context),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 318,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      clipBehavior: Clip.none,
                      itemCount: recommended.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final book = recommended[index];
                        return BookCard(
                          book: book,
                          onTap: () => _openBook(context, book),
                        );
                      },
                    ),
                  ),
                ],
                if (popular.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  SectionHeader(
                    title: 'الأكثر قراءة',
                    subtitle: 'اختيارات القراء هذا الأسبوع',
                    actionLabel: 'المزيد',
                    onAction: () => _browse(context, kind: BookKind.text),
                  ),
                  const SizedBox(height: 14),
                  for (final book in popular.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BookListTile(
                        book: book,
                        onTap: () => _openBook(context, book),
                      ),
                    ),
                ],
                if (audioBooks.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  SectionHeader(
                    title: 'استمع الآن',
                    subtitle: 'كتب صوتية كاملة بصوت دافئ',
                    actionLabel: 'كل الصوتيات',
                    onAction: () =>
                        _browse(context, kind: BookKind.audio),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      clipBehavior: Clip.none,
                      itemCount: audioBooks.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final book = audioBooks[index];
                        return _AudioHighlightCard(
                          book: book,
                          isPodcast: false,
                          onTap: () => _openAudio(context, book),
                        );
                      },
                    ),
                  ),
                ],
                if (podcasts.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  SectionHeader(
                    title: 'بودكاست ثقافي',
                    subtitle: 'حلقات عربية في الأدب والفكر والحياة',
                    actionLabel: 'كل البودكاست',
                    onAction: () =>
                        _browse(context, kind: BookKind.podcast),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      clipBehavior: Clip.none,
                      itemCount: podcasts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final book = podcasts[index];
                        return _AudioHighlightCard(
                          book: book,
                          isPodcast: true,
                          onTap: () => _openAudio(context, book),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.folder_open_rounded,
                            color: colors.onSecondaryContainer,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'عندك كتاب على جهازك؟',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'أضف ملفات PDF و EPUB و TXT واقرأها كنص متصل داخل المكتبة.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: () => _openImport(context),
                                icon: const Icon(
                                  Icons.library_add_rounded,
                                  size: 18,
                                ),
                                label: const Text('استيراد كتاب'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueHero extends StatelessWidget {
  const _ContinueHero({
    required this.book,
    required this.progress,
    required this.isContinue,
    required this.lastReadAt,
    required this.onTap,
  });

  final Book book;
  final double progress;
  final bool isContinue;
  final DateTime? lastReadAt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = coverPalettes[book.coverStyle % coverPalettes.length];
    final percent = progress.clamp(0.0, 1.0).toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.lerp(palette.start, Colors.black, 0.08)!,
              Color.lerp(palette.end, Colors.black, 0.24)!,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -50,
              top: -70,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.accent.withValues(alpha: 0.1),
                ),
              ),
            ),
            Positioned(
              right: -30,
              bottom: -90,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookCover(
                    book: book,
                    width: 96,
                    radius: 16,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isContinue
                                  ? Icons.auto_stories_rounded
                                  : Icons.auto_awesome_rounded,
                              size: 15,
                              color: palette.accent,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isContinue ? 'متابعة القراءة' : 'اختيار الأسبوع',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: palette.accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (isContinue) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: percent,
                              minHeight: 5,
                              color: palette.accent,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${percentLabel(percent)}${lastReadAt == null ? '' : ' • آخر قراءة ${lastReadLabel(lastReadAt!)}'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ] else ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _HeroPill(
                                icon: Icons.star_rounded,
                                label: book.rating.toStringAsFixed(1),
                                accent: palette.accent,
                              ),
                              _HeroPill(
                                icon: Icons.schedule_rounded,
                                label: formatReadingMinutes(
                                  book.readingMinutes,
                                ),
                                accent: palette.accent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.accent,
                            foregroundColor: const Color(0xFF1F1608),
                            minimumSize: const Size(64, 46),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          ),
                          onPressed: onTap,
                          icon: const Icon(
                            Icons.play_arrow_rounded,
                            size: 21,
                          ),
                          label: Text(
                            isContinue ? 'تابع من حيث توقفت' : 'ابدأ القراءة',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: accent),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioHighlightCard extends StatelessWidget {
  const _AudioHighlightCard({
    required this.book,
    required this.isPodcast,
    required this.onTap,
  });

  final Book book;
  final bool isPodcast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = coverPalettes[book.coverStyle % coverPalettes.length];

    return SizedBox(
      width: 278,
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: colors.outlineVariant),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  colors.surfaceContainerHigh,
                  colors.surfaceContainer,
                ],
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BookCover(
                      book: book,
                      width: 64,
                      height: 90,
                      radius: 13,
                      showShadow: false,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                              const SizedBox(width: 5),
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
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Color(0xFF1F1608),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'استمع الآن',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${formatListenLength(book.listenSeconds)} • ${arDigits(book.chapters.length)} حلقات',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
