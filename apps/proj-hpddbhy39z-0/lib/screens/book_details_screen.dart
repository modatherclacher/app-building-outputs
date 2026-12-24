import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../theme.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/shelf_sheets.dart';
import 'audio_player_screen.dart';
import 'reader_screen.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.bookId});

  final String bookId;

  void _openReader(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(bookId: bookId),
      ),
    );
  }

  void _openAudio(BuildContext context, Book book, {int episodeIndex = 0}) {
    final audio = AudioScope.read(context);
    audio.playBook(book, episodeIndex: episodeIndex);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AudioPlayerScreen(),
      ),
    );
  }

  void _toggleDownload(BuildContext context, Book book) {
    final controller = LibraryScope.read(context);
    final added = controller.toggleDownload(book.id);
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'تم حفظ «${book.title}» للاستماع والقراءة دون اتصال.'
                : 'تمت إزالة «${book.title}» من المحمّل.',
          ),
        ),
      );
  }

  Future<void> _removeImported(BuildContext context, Book book) async {
    final controller = LibraryScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('إزالة الكتاب؟'),
          content: Text(
            'سيُحذف «${book.title}» من مكتبتك مع تقدم القراءة والرفوف. لا يمكن التراجع.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('إزالة'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    controller.removeImportedBook(book.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final book = controller.bookById(bookId);
    if (book == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الكتاب')),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'الكتاب غير موجود',
          message: 'ربما أزلت هذا الكتاب من مكتبتك.',
        ),
      );
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = coverPalettes[book.coverStyle % coverPalettes.length];
    final favorite = controller.isFavorite(book.id);
    final downloaded = controller.isDownloaded(book.id);
    final completed = controller.isCompleted(book.id);
    final progress = controller.progressPercent(book.id);
    final reading = controller.progressFor(book.id);
    final shelves = controller.shelvesForBook(book.id);
    final similar = controller.similarTo(book);
    final isAudio = book.isAudio;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 332,
            backgroundColor: colors.surfaceContainerLowest,
            surfaceTintColor: Colors.transparent,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _HeroIconButton(
                tooltip: 'رجوع',
                icon: Icons.arrow_back_rounded,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            actions: [
              _HeroIconButton(
                tooltip: downloaded
                    ? 'إزالة من المحمّل'
                    : 'تحميل للاستخدام دون اتصال',
                icon: downloaded
                    ? Icons.offline_pin_rounded
                    : Icons.download_for_offline_outlined,
                color: downloaded ? colors.primary : Colors.white,
                onPressed: () => _toggleDownload(context, book),
              ),
              if (book.imported)
                _HeroIconButton(
                  tooltip: 'إزالة من المكتبة',
                  icon: Icons.delete_outline_rounded,
                  onPressed: () => _removeImported(context, book),
                ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _DetailsHero(book: book, palette: palette),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      MetaPill(
                        label: '${book.category.emoji} ${book.category.label}',
                        foreground: colors.onPrimaryContainer,
                        background: colors.primaryContainer,
                      ),
                      MetaPill(
                        label: book.kindLabel,
                        icon: isAudio
                            ? (book.kind == BookKind.podcast
                                ? Icons.podcasts_rounded
                                : Icons.headphones_rounded)
                            : Icons.menu_book_rounded,
                      ),
                      MetaPill(label: '${book.year}', icon: Icons.history_rounded),
                      if (book.imported)
                        MetaPill(
                          label: 'من ملفاتي${book.formatLabel == null ? '' : ' • ${book.formatLabel}'}',
                          icon: Icons.folder_special_outlined,
                          foreground: colors.onSecondaryContainer,
                          background: colors.secondaryContainer,
                        ),
                      if (completed)
                        MetaPill(
                          label: 'مكتمل',
                          icon: Icons.verified_rounded,
                          foreground: colors.onSecondaryContainer,
                          background: colors.secondaryContainer,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(book.title, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 17,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          book.author,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (book.narrator != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.mic_none_rounded,
                          size: 17,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            book.narrator!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatItem(
                            value: book.rating.toStringAsFixed(1),
                            label: 'تقييم القراء',
                            icon: Icons.star_rounded,
                          ),
                        ),
                        _StatDivider(color: colors.outlineVariant),
                        Expanded(
                          child: _StatItem(
                            value: arDigits(book.chapters.length),
                            label: isAudio ? 'حلقات' : 'فصول',
                            icon: isAudio
                                ? Icons.queue_music_rounded
                                : Icons.menu_book_rounded,
                          ),
                        ),
                        _StatDivider(color: colors.outlineVariant),
                        Expanded(
                          child: _StatItem(
                            value: isAudio
                                ? formatListenLength(book.listenSeconds)
                                : formatReadingMinutes(book.readingMinutes),
                            label: isAudio ? 'مدة الاستماع' : 'زمن القراءة',
                            icon: isAudio
                                ? Icons.schedule_rounded
                                : Icons.schedule_rounded,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isAudio && progress > 0.005) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                completed
                                    ? Icons.verified_rounded
                                    : Icons.menu_book_rounded,
                                color: colors.primary,
                                size: 19,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  completed
                                      ? 'أتممت هذه القراءة'
                                      : 'تقدم القراءة',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                percentLabel(progress),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                            ),
                          ),
                          if (reading != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'آخر قراءة: ${lastReadLabel(reading.updatedAt)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    'عن الكتاب',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.description,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.8,
                    ),
                  ),
                  if (book.tags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in book.tags)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: colors.outlineVariant,
                              ),
                            ),
                            child: Text(
                              '#$tag',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  if (shelves.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final shelf in shelves)
                          MetaPill(
                            label: shelf.name,
                            emojis: shelf.emoji,
                            foreground: colors.onSurface,
                            background: colors.surfaceContainerHigh,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton.icon(
                    onPressed: () => showShelfPickerSheet(context, book.id),
                    icon: const Icon(Icons.bookmarks_outlined, size: 20),
                    label: Text(
                      shelves.isEmpty ? 'أضف إلى رف' : 'تعديل الرفوف',
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isAudio ? 'الحلقات' : 'الفصول',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        isAudio
                            ? '${arDigits(book.chapters.length)} حلقات كاملة'
                            : '${arDigits(book.chapters.length)} فصول كاملة',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < book.chapters.length; i++) ...[
                          if (i > 0)
                            Divider(height: 1, color: colors.outlineVariant),
                          _ChapterTile(
                            index: i,
                            chapter: book.chapters[i],
                            book: book,
                            onTap: () {
                              if (isAudio) {
                                _openAudio(context, book, episodeIndex: i);
                              } else {
                                _openReader(context);
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isAudio
                        ? 'الحلقات كاملة ومتاحة للاستماع دون اتصال بعد التحميل.'
                        : 'النص كامل ومتصل داخل القارئ، مع حفظ آخر موضع قراءة تلقائيًا.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (similar.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text(
                      'قد يعجبك أيضًا',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 312,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        itemCount: similar.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final item = similar[index];
                          return BookCard(
                            book: item,
                            width: 134,
                            showProgress: false,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      BookDetailsScreen(bookId: item.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  if (book.imported) ...[
                    const SizedBox(height: 20),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => _removeImported(context, book),
                        icon: const Icon(Icons.delete_outline_rounded, size: 19),
                        label: const Text('إزالة الكتاب من المكتبة'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _DetailsBottomBar(
        book: book,
        favorite: favorite,
        isAudio: isAudio,
        hasProgress: progress > 0.005,
        completed: completed,
        onFavorite: () {
          HapticFeedback.selectionClick();
          controller.toggleFavorite(book.id);
        },
        onPrimary: () {
          if (isAudio) {
            _openAudio(context, book);
          } else {
            _openReader(context);
          }
        },
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  const _HeroIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color = Colors.white,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.36),
          foregroundColor: color,
        ),
        icon: Icon(icon),
      ),
    );
  }
}

class _DetailsHero extends StatelessWidget {
  const _DetailsHero({required this.book, required this.palette});

  final Book book;
  final CoverPalette palette;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                palette.start,
                Color.lerp(palette.end, colors.surfaceContainerLowest, 0.25)!,
                colors.surfaceContainerLowest,
              ],
              stops: const [0, 0.62, 1],
            ),
          ),
        ),
        Positioned(
          top: 42,
          right: -50,
          child: Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.accent.withValues(alpha: 0.09),
            ),
          ),
        ),
        Positioned(
          top: 110,
          left: -70,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.07),
                width: 1.5,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 54, bottom: 16),
            child: BookCover(
              book: book,
              width: 148,
              radius: 20,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 48, color: color);
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: colors.primary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 11.5,
              height: 1.35,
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
    required this.book,
    required this.onTap,
  });

  final int index;
  final BookChapter chapter;
  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isAudio = book.isAudio;
    final subtitle = isAudio
        ? '${formatListenLength(chapter.seconds)} • ${chapter.body}'
        : '${arDigits(chapter.body.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).length)} كلمة';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: isAudio
                  ? Icon(
                      Icons.play_arrow_rounded,
                      color: colors.onPrimaryContainer,
                      size: 24,
                    )
                  : Text(
                      arDigits(index + 1),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onPrimaryContainer,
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
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: isAudio ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              isAudio
                  ? Icons.play_circle_outline_rounded
                  : Icons.chevron_left_rounded,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsBottomBar extends StatelessWidget {
  const _DetailsBottomBar({
    required this.book,
    required this.favorite,
    required this.isAudio,
    required this.hasProgress,
    required this.completed,
    required this.onFavorite,
    required this.onPrimary,
  });

  final Book book;
  final bool favorite;
  final bool isAudio;
  final bool hasProgress;
  final bool completed;
  final VoidCallback onFavorite;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final primaryLabel = isAudio
        ? 'استمع الآن'
        : hasProgress
            ? (completed ? 'إعادة القراءة' : 'متابعة القراءة')
            : 'اقرأ الآن';
    final primaryIcon = isAudio
        ? Icons.play_arrow_rounded
        : (hasProgress && !completed
            ? Icons.auto_stories_rounded
            : Icons.menu_book_rounded);

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: colors.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              IconButton.filledTonal(
                tooltip: favorite
                    ? 'إزالة من المفضلة'
                    : 'إضافة إلى المفضلة',
                onPressed: onFavorite,
                icon: Icon(
                  favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: favorite ? colors.tertiary : colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onPrimary,
                  icon: Icon(primaryIcon, size: 22),
                  label: Text(primaryLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
