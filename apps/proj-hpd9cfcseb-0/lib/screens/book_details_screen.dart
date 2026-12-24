import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'player_screen.dart';
import 'reader_screen.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final book = store.bookById(bookId);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (book == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الكتاب')),
        body: EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'الكتاب غير موجود',
          message: 'ربما أُزيل هذا الكتاب من المكتبة.',
          actionLabel: 'العودة إلى المكتبة',
          onAction: () => Navigator.of(context).pop(),
        ),
      );
    }

    final progress = store.progressOf(book.id);
    final ratio = store.completionRatio(book.id);
    final isCompleted = store.isCompleted(book.id);
    final isFavorite = store.isFavorite(book.id);
    final isDownloaded = store.isBookDownloaded(book.id);
    AudioTrack? audioTrack;
    if (book.hasAudio) {
      for (final track in store.tracks) {
        if (track.bookId == book.id) {
          audioTrack = track;
          break;
        }
      }
    }
    final related = store.books
        .where((item) => item.id != book.id && item.category == book.category)
        .take(8)
        .toList();

    final progressRatio = ratio.clamp(0.0, 1.0);
    final readLabel = isCompleted
        ? 'أعد القراءة من البداية'
        : (progress != null && (progress.pageIndex > 0 || ratio >= 1)
            ? 'تابع القراءة'
            : 'اقرأ الآن');

    void openReader() {
      HapticFeedback.selectionClick();
      final store = LibraryScope.read(context);
      if (isCompleted) {
        store.restartBook(book.id);
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ReaderScreen(book: book, initialPage: 0),
          ),
        );
        return;
      }
      final startPage = store.progressOf(book.id)?.pageIndex ?? 0;
      store.openBook(book.id);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReaderScreen(book: book, initialPage: startPage),
        ),
      );
    }

    void toggleFavorite() {
      final store = LibraryScope.read(context);
      final wasFavorite = store.isFavorite(book.id);
      store.toggleFavorite(book.id);
      HapticFeedback.selectionClick();
      showAppSnack(
        context,
        wasFavorite ? 'أُزيل الكتاب من المفضلة' : 'أُضيف الكتاب إلى المفضلة',
      );
    }

    final coverShadow = BoxShadow(
      color: Colors.black.withValues(alpha: 0.45),
      blurRadius: 30,
      offset: const Offset(0, 16),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الكتاب'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
            onPressed: toggleFavorite,
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? scheme.tertiary : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 168,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [coverShadow],
                ),
                child: BookCover(book: book, radius: 18),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    book.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.author,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetaChip(
                          icon: Icons.category_outlined, label: book.category),
                      _MetaChip(
                          icon: Icons.history_edu_rounded, label: book.year),
                      if (book.userAdded)
                        const _MetaChip(
                          icon: Icons.person_outline_rounded,
                          label: 'إضافة شخصية',
                        ),
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isCompleted
                                    ? Icons.workspace_premium_rounded
                                    : Icons.auto_stories_rounded,
                                color: scheme.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isCompleted
                                      ? 'أتممت هذا الكتاب'
                                      : 'تقدمك في القراءة',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              Text(
                                '${arabicDigits((progressRatio * 100).round())}٪',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progressRatio,
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isCompleted
                                ? 'يمكنك إعادة القراءة في أي وقت.'
                                : 'آخر صفحة: ${arabicDigits(progress.pageIndex + 1)} من ${arabicDigits(book.pageCount)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: openReader,
                    icon: Icon(
                      isCompleted
                          ? Icons.replay_rounded
                          : (readLabel == 'تابع القراءة'
                              ? Icons.play_arrow_rounded
                              : Icons.menu_book_rounded),
                    ),
                    label: Text(readLabel),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (audioTrack != null)
                        OutlinedButton.icon(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            store.playTrack(audioTrack!);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PlayerScreen(trackId: audioTrack!.id),
                              ),
                            );
                          },
                          icon: const Icon(Icons.headphones_rounded),
                          label: const Text('استمع'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          showAddToShelfSheet(context, book);
                        },
                        icon: const Icon(Icons.collections_bookmark_outlined),
                        label: const Text('أضف إلى رف'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        final store = LibraryScope.read(context);
                        final added = store.toggleBookDownload(book.id);
                        HapticFeedback.selectionClick();
                        showAppSnack(
                          context,
                          added
                              ? 'أُضيف الكتاب إلى المحفوظات دون اتصال'
                              : 'أُزيل الكتاب من المحفوظات',
                        );
                      },
                      icon: Icon(
                        isDownloaded
                            ? Icons.offline_pin_rounded
                            : Icons.download_for_offline_outlined,
                      ),
                      label: Text(
                        isDownloaded
                            ? 'محفوظ للقراءة دون اتصال'
                            : 'احفظ للقراءة دون اتصال',
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            icon: Icons.auto_stories_outlined,
                            value: '${arabicDigits(book.pageCount)} صفحة',
                            label: 'الحجم',
                          ),
                        ),
                        Expanded(
                          child: _StatTile(
                            icon: audioTrack != null
                                ? Icons.schedule_rounded
                                : Icons.article_outlined,
                            value: audioTrack != null
                                ? formatDuration(
                                    Duration(
                                        seconds: audioTrack.durationSeconds),
                                  )
                                : 'نصية',
                            label:
                                audioTrack != null ? 'مدة الاستماع' : 'الصيغة',
                          ),
                        ),
                        const Expanded(
                          child: _StatTile(
                            icon: Icons.translate_rounded,
                            value: 'العربية',
                            label: 'اللغة',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('نبذة عن الكتاب', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text(
                    book.description,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.75,
                    ),
                  ),
                ],
              ),
            ),
            if (related.isNotEmpty) ...[
              const SectionHeader(
                title: 'من المكتبة',
                subtitle: 'كتب تشبه ما اخترته',
              ),
              BookStrip(
                books: related,
                onTap: (relatedBook) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BookDetailsScreen(bookId: relatedBook.id),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Icon(icon, size: 22, color: scheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
