import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../format.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/shelf_dialog.dart';
import 'audio_player_screen.dart';
import 'reader_screen.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({
    super.key,
    required this.state,
    required this.bookId,
  });

  final AppState state;
  final String bookId;

  void _openReader(
    BuildContext context,
    Book book, {
    double? initialFraction,
    String? chapterHint,
  }) {
    state.openBook(book.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(
          state: state,
          bookId: book.id,
          initialFraction: initialFraction,
          chapterHint: chapterHint,
        ),
      ),
    );
  }

  void _playAudio(BuildContext context, AudioTrack track) {
    final isCurrent = state.currentTrack?.id == track.id;
    if (!isCurrent) {
      state.openAudioTrack(track);
    } else if (!state.isPlaying) {
      state.toggleAudioPlay();
    }
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AudioPlayerScreen(state: state),
      ),
    );
  }

  Future<void> _confirmDeleteImported(BuildContext context, Book book) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الكتاب من المكتبة؟'),
        content: Text(
          'سيُحذف «${book.title}» من مكتبتك مع تقدم القراءة وحفظه في التحميلات والرفوف. لا يمكن التراجع عن هذا الإجراء.',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف الكتاب'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    state.removeImportedBook(book.id);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('حُذف «${book.title}» من المكتبة')),
      );
  }

  void _showAddToShelfSheet(BuildContext context, Book book) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => AnimatedBuilder(
        animation: state,
        builder: (_, __) => _AddToShelfSheet(state: state, book: book),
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
        final book = state.bookById(bookId);
        if (book == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('تفاصيل الكتاب')),
            body: EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'الكتاب غير موجود',
              message: 'ربما أُزيل هذا الكتاب من المكتبة أو حُذف من مكتبتك.',
              actionLabel: 'رجوع',
              actionIcon: Icons.arrow_back_rounded,
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final favorite = state.isFavorite(book.id);
        final progress = state.progressFor(book.id);
        final completed = state.isCompleted(book.id);
        final downloaded = state.isDownloaded(book.id);
        final percent = arDigits((progress * 100).round().toString());
        final track = bookAudioTrack(book);
        final related = state.books
            .where((b) => b.category == book.category && b.id != book.id)
            .take(10)
            .toList();

        final ctaLabel = completed
            ? 'إعادة القراءة'
            : (progress > 0.01 ? 'متابعة القراءة' : 'اقرأ الآن');
        final ctaIcon = completed
            ? Icons.restart_alt_rounded
            : (progress > 0.01
                ? Icons.play_arrow_rounded
                : Icons.menu_book_rounded);

        return Scaffold(
          appBar: AppBar(
            title: const Text('تفاصيل الكتاب'),
            actions: [
              IconButton(
                tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  state.toggleFavorite(book.id);
                  final nowFavorite = state.isFavorite(book.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          nowFavorite
                              ? 'أُضيف «${book.title}» إلى المفضلة'
                              : 'أُزيل «${book.title}» من المفضلة',
                        ),
                      ),
                    );
                },
                icon: Icon(
                  favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: favorite ? scheme.primary : null,
                ),
              ),
              IconButton(
                tooltip: 'إضافة إلى رف',
                onPressed: () => _showAddToShelfSheet(context, book),
                icon: const Icon(Icons.playlist_add_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(
                padding: const EdgeInsets.only(bottom: 36),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BookCover(book: book, width: 126, borderRadius: 18),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                book.title,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.headlineSmall
                                    ?.copyWith(fontSize: 22),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                book.author,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  MetaPill(
                                    icon: Icons.category_outlined,
                                    label: book.category.label,
                                    color: scheme.primary,
                                  ),
                                  MetaPill(
                                    icon: book.isImported
                                        ? Icons.upload_file_rounded
                                        : Icons.auto_stories_rounded,
                                    label: book.isImported
                                        ? '${book.source} • ${formatBytes(book.importedBytes ?? 0)}'
                                        : book.source,
                                  ),
                                  MetaPill(
                                    icon: Icons.text_fields_rounded,
                                    label: '${groupedNumber(book.wordCount)} كلمة',
                                  ),
                                  MetaPill(
                                    icon: Icons.schedule_rounded,
                                    label:
                                        'نحو ${formatMinutes(book.estimatedMinutes)}',
                                  ),
                                  if (track != null)
                                    MetaPill(
                                      icon: Icons.headphones_rounded,
                                      label: 'كتاب صوتي',
                                      color: scheme.primary,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _openReader(context, book),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(64, 52),
                          ),
                          icon: Icon(ctaIcon),
                          label: Text(ctaLabel),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            if (track != null)
                              OutlinedButton.icon(
                                onPressed: () => _playAudio(context, track),
                                icon: Icon(
                                  state.currentTrack?.id == track.id &&
                                          state.isPlaying
                                      ? Icons.graphic_eq_rounded
                                      : Icons.headphones_rounded,
                                ),
                                label: Text(
                                  state.currentTrack?.id == track.id
                                      ? 'المشغل الصوتي'
                                      : 'استمع',
                                ),
                              ),
                            OutlinedButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                final wasDownloaded = state.isDownloaded(book.id);
                                state.toggleBookDownload(book.id);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        wasDownloaded
                                            ? 'أُزيل الكتاب من المحفوظات'
                                            : 'تم حفظ الكتاب للقراءة دون إنترنت',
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
                                downloaded
                                    ? 'محفوظ دون إنترنت'
                                    : 'حفظ للقراءة دون إنترنت',
                              ),
                            ),
                            if (book.isImported)
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _confirmDeleteImported(context, book),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: scheme.error,
                                  side: BorderSide(
                                    color: scheme.error.withValues(alpha: 0.5),
                                  ),
                                ),
                                icon: const Icon(Icons.delete_outline_rounded),
                                label: const Text('حذف الكتاب'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (completed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: SurfaceBox(
                        radius: 20,
                        padding: const EdgeInsets.all(14),
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            Color.alphaBlend(
                              AppTheme.gold.withValues(alpha: 0.24),
                              scheme.surfaceContainer,
                            ),
                            scheme.surfaceContainer,
                          ],
                        ),
                        child: Row(
                          children: [
                            MediaQuery.withClampedTextScaling(
                              maxScaleFactor: 1.15,
                              child: const Text(
                                '🏆',
                                style: TextStyle(fontSize: 28),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'أتممتَ هذا الكتاب 🎉',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: scheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'يمكنك إعادة القراءة أو الاستماع إليه في أي وقت، وسيبقى محفوظًا في قائمة المكتملة.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (progress > 0.005)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: SurfaceBox(
                        radius: 18,
                        padding: const EdgeInsets.all(14),
                        color: scheme.surfaceContainerLow,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 46,
                              height: 46,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: progress,
                                    strokeWidth: 4.5,
                                    backgroundColor: scheme.outlineVariant
                                        .withValues(alpha: 0.5),
                                  ),
                                  Text(
                                    '٪$percent',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: scheme.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    completed ? 'قراءة مكتملة' : 'تقدم القراءة',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    completed
                                        ? 'أتممتَ الكتاب كاملًا — أحسنت!'
                                        : 'تابع من حيث توقفت، وسنحفظ موضعك تلقائيًا.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  _Heading(title: 'نبذة عن الكتاب'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      book.description,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.8),
                    ),
                  ),
                  _Heading(
                    title: book.isImported ? 'فصول النص المستورد' : 'الفصول',
                    trailing:
                        '${arNum(book.chapters.length)} ${book.chapters.length <= 2 ? 'فصل' : 'فصول'}',
                  ),
                  for (var i = 0; i < book.chapters.length; i++)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: _ChapterTile(
                        index: i,
                        chapter: book.chapters[i],
                        minutes: _chapterMinutes(book.chapters[i]),
                        onTap: () => _openReader(
                          context,
                          book,
                          initialFraction: _chapterStartFraction(book, i),
                          chapterHint: book.chapters[i].title,
                        ),
                      ),
                    ),
                  if (track != null) ...[
                    _Heading(title: 'الكتاب الصوتي'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _AudioCard(
                        track: track,
                        state: state,
                        onPlay: () => _playAudio(context, track),
                      ),
                    ),
                  ],
                  if (related.isNotEmpty) ...[
                    _Heading(title: 'كتب ذات صلة'),
                    SizedBox(
                      height: 168,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: related.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final other = related[index];
                          return SizedBox(
                            width: 112,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                BookCover(book: other, borderRadius: 14),
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => BookDetailsScreen(
                                            state: state,
                                            bookId: other.id,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  int _chapterWords(BookChapter chapter) =>
      RegExp(r'\S+').allMatches(chapter.body).length;

  int _chapterMinutes(BookChapter chapter) {
    final minutes = (_chapterWords(chapter) / 170).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  double _chapterStartFraction(Book book, int index) {
    var total = 0;
    var before = 0;
    for (var i = 0; i < book.chapters.length; i++) {
      final length =
          book.chapters[i].title.length + book.chapters[i].body.length;
      total += length;
      if (i < index) before += length;
    }
    if (total <= 0) return 0;
    return (before / total).clamp(0.0, 0.95).toDouble();
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.index,
    required this.chapter,
    required this.minutes,
    required this.onTap,
  });

  final int index;
  final BookChapter chapter;
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.14),
                ),
                child: Text(
                  arNum(index + 1),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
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
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'نحو ${formatMinutes(minutes)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.play_circle_outline_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AudioCard extends StatelessWidget {
  const _AudioCard({
    required this.track,
    required this.state,
    required this.onPlay,
  });

  final AudioTrack track;
  final AppState state;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCurrent = state.currentTrack?.id == track.id;
    final playing = isCurrent && state.isPlaying;
    final fraction = state.audioFraction(track);
    final label = !isCurrent
        ? 'استمع الآن'
        : (playing ? 'متابعة الاستماع' : 'استئناف الاستماع');

    return SurfaceBox(
      radius: 22,
      padding: const EdgeInsets.all(14),
      gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color.alphaBlend(
            paletteFor(track.paletteIndex).end.withValues(alpha: 0.2),
            scheme.surfaceContainer,
          ),
          scheme.surfaceContainer,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AudioArtwork(
                paletteIndex: track.paletteIndex,
                emoji: track.emoji,
                size: 68,
                borderRadius: 16,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      track.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      track.byline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatDurationLong(track.durationSeconds)} • ${arNum(track.chapters.length)} فصول',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (fraction > 0.005) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: fraction, minHeight: 4),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onPlay,
            icon: Icon(playing ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded),
            label: Text(label),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'التشغيل الصوتي تجريبي في هذه النسخة التجريبية (بدون ملفات صوتية حقيقية).',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddToShelfSheet extends StatelessWidget {
  const _AddToShelfSheet({required this.state, required this.book});

  final AppState state;
  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelves = state.shelves;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'إضافة إلى رف',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 4),
          Text(
            'اختر الرفوف التي تريد إضافة «${book.title}» إليها:',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (shelves.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Column(
                        children: [
                          Icon(
                            Icons.collections_bookmark_outlined,
                            size: 40,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'لا توجد رفوف بعد — أنشئ أول رف لك أدناه.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final shelf in shelves)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ShelfChoice(
                          state: state,
                          shelf: shelf,
                          bookId: book.id,
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () async {
              final shelf = await showCreateShelfDialog(context, state);
              if (shelf == null) return;
              state.addToShelf(shelf.id, book.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      'أُنشئ رف «${shelf.name}» وأُضيف إليه الكتاب',
                    ),
                  ),
                );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('إنشاء رف جديد وإضافة الكتاب'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('تم'),
          ),
        ],
      ),
    );
  }
}

class _ShelfChoice extends StatelessWidget {
  const _ShelfChoice({
    required this.state,
    required this.shelf,
    required this.bookId,
  });

  final AppState state;
  final Shelf shelf;
  final String bookId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inShelf = state.isInShelf(shelf.id, bookId);
    final palette = paletteFor(shelf.paletteIndex);
    return Material(
      color: inShelf
          ? Color.alphaBlend(
              scheme.primary.withValues(alpha: 0.14),
              scheme.surfaceContainer,
            )
          : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: inShelf
              ? scheme.primary.withValues(alpha: 0.6)
              : scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          if (inShelf) {
            state.removeFromShelf(shelf.id, bookId);
          } else {
            state.addToShelf(shelf.id, bookId);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [palette.end, palette.start],
                  ),
                ),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: Text(shelf.emoji, style: const TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      shelf.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${arNum(shelf.bookIds.length)} ${shelf.bookIds.length <= 2 ? 'كتاب' : 'كتب'}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                inShelf
                    ? Icons.check_circle_rounded
                    : Icons.add_circle_outline_rounded,
                color: inShelf ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
