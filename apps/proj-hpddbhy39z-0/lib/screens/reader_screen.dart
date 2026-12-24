import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/library_controller.dart';
import '../state/scopes.dart';
import '../widgets/celebration_dialog.dart';
import '../widgets/common.dart';
import '../widgets/reader_settings_sheet.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _chapterKeys = <int, GlobalKey>{};

  late LibraryController _library;
  bool _didInit = false;
  bool _restored = false;
  Timer? _saveTimer;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restorePosition());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      _didInit = true;
      _library = LibraryScope.read(context);
      _progress = _library.progressPercent(widget.bookId);
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _saveNow();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _restorePosition() {
    if (!mounted || _library.bookById(widget.bookId) == null) return;
    final saved = _library.progressFor(widget.bookId);
    if (saved != null &&
        saved.scrollOffset > 0 &&
        _scrollController.hasClients) {
      final max = _scrollController.position.maxScrollExtent;
      if (max > 0) {
        _scrollController.jumpTo(saved.scrollOffset.clamp(0.0, max).toDouble());
      }
    }
    _restored = true;
    _refreshProgressFromScroll();
    _scheduleSave();
  }

  void _refreshProgressFromScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final max = position.maxScrollExtent;
    final saved = _library.progressPercent(widget.bookId);
    final double next;
    if (max <= 0) {
      next = saved;
    } else {
      next = (position.pixels / max).clamp(0.0, 1.0).toDouble();
    }
    if ((next - _progress).abs() > 0.002 && mounted) {
      setState(() => _progress = next);
    }
  }

  void _onScroll() {
    if (!_restored) return;
    _refreshProgressFromScroll();
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _saveNow);
  }

  void _saveNow() {
    if (!_scrollController.hasClients) return;
    final book = _library.bookById(widget.bookId);
    if (book == null || !book.hasText) return;
    final position = _scrollController.position;
    final max = position.maxScrollExtent;
    final offset = position.pixels.clamp(0.0, max < 0 ? 0.0 : max).toDouble();
    final double percent;
    if (max <= 0) {
      percent = _progress.clamp(0.0, 1.0).toDouble();
    } else {
      percent = (offset / max).clamp(0.0, 1.0).toDouble();
    }
    _library.updateProgress(
      widget.bookId,
      percent: percent,
      scrollOffset: offset,
    );
  }

  Future<void> _finishBook(Book book) async {
    final wasCompleted = _library.isCompleted(book.id);
    _saveTimer?.cancel();
    _saveNow();
    _library.markCompleted(book.id);
    final leave = await showCelebrationDialog(
      context,
      book: book,
      firstTime: !wasCompleted,
    );
    if (!mounted) return;
    if (leave == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openChapters(Book book) async {
    final controller = LibraryScope.read(context);
    await showDetentSheet<void>(
      context,
      initialSize: 0.72,
      minSize: 0.45,
      maxSize: 0.92,
      builder: (sheetContext, scrollController) {
        return _ReaderMenuSheet(
          book: book,
          scrollController: scrollController,
          onChapterTap: (index) {
            Navigator.of(sheetContext).pop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _jumpToChapter(index);
            });
          },
        );
      },
    );
    if (!mounted || controller.bookById(widget.bookId) == null) return;
  }

  Future<void> _jumpToChapter(int index) async {
    if (!mounted) return;
    if (index == 0) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    final key = _chapterKeys[index];
    final chapterContext = key?.currentContext;
    if (chapterContext != null) {
      await Scrollable.ensureVisible(
        chapterContext,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        alignment: 0.02,
      );
    }
  }

  Color _accentFor(ReaderTheme readerTheme) {
    if (readerTheme == ReaderTheme.warm) return const Color(0xFF8A5A14);
    return const Color(0xFFE9B65C);
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final book = controller.bookById(widget.bookId);
    if (book == null || !book.hasText) {
      return Scaffold(
        appBar: AppBar(title: const Text('القارئ')),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'الكتاب غير متاح',
          message: 'لم نعد نجد هذا الكتاب في مكتبتك.',
        ),
      );
    }

    final settings = controller.readerSettings;
    final readerTheme = settings.theme;
    final accent = _accentFor(readerTheme);
    final favorite = controller.isFavorite(book.id);
    final completed = controller.isCompleted(book.id);
    final topInset = MediaQuery.paddingOf(context).top;
    final textAlign = settings.justify ? TextAlign.justify : TextAlign.start;
    final baseTextStyle = TextStyle(
      color: readerTheme.foreground,
      fontSize: settings.fontSize,
      height: settings.lineHeight,
      fontWeight: FontWeight.w400,
      fontFamilyFallback:
          settings.font.fallback.isEmpty ? null : settings.font.fallback,
    );

    return Scaffold(
      backgroundColor: readerTheme.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(22, topInset + 86, 22, 44),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${book.category.emoji} ${book.category.label}',
                        style: TextStyle(
                          color: accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        book.title,
                        style: TextStyle(
                          color: readerTheme.foreground,
                          fontSize: 30,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.author,
                        style: TextStyle(
                          color: readerTheme.muted,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _ReaderMeta(
                            icon: Icons.menu_book_rounded,
                            label: '${arDigits(book.chapters.length)} فصول',
                            color: readerTheme.muted,
                          ),
                          _ReaderMeta(
                            icon: Icons.schedule_rounded,
                            label:
                                '${formatReadingMinutes(book.readingMinutes)} قراءة',
                            color: readerTheme.muted,
                          ),
                          if (book.formatLabel != null)
                            _ReaderMeta(
                              icon: Icons.attach_file_rounded,
                              label: book.formatLabel!,
                              color: readerTheme.muted,
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _Ornament(color: accent.withValues(alpha: 0.7)),
                      const SizedBox(height: 26),
                      for (var i = 0; i < book.chapters.length; i++) ...[
                        if (i > 0) ...[
                          const SizedBox(height: 24),
                          _Ornament(
                            color: accent.withValues(alpha: 0.5),
                            symbol: '•  •  •',
                          ),
                          const SizedBox(height: 28),
                        ],
                        _ChapterBlock(
                          key: _chapterKeys.putIfAbsent(i, GlobalKey.new),
                          chapter: book.chapters[i],
                          chapterNumber: i + 1,
                          accent: accent,
                          foreground: readerTheme.foreground,
                          muted: readerTheme.muted,
                          textStyle: baseTextStyle,
                          headingFontFallback: settings.font.fallback,
                          textAlign: textAlign,
                        ),
                      ],
                      const SizedBox(height: 36),
                      Container(
                        padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                        decoration: BoxDecoration(
                          color: readerTheme.foreground.withValues(alpha: 0.045),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              completed
                                  ? Icons.verified_rounded
                                  : Icons.auto_awesome_rounded,
                              color: accent,
                              size: 34,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              completed ? 'كتاب مكتمل' : 'تمت',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: readerTheme.foreground,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              completed
                                  ? 'أتممت هذه القراءة. يمكنك الاحتفاء بإنجازك من جديد أو العودة إلى أي فصل.'
                                  : 'وصلت إلى الخاتمة. وثّق إنجازك واحتفِ بلحظة إتمام الكتاب.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: readerTheme.muted,
                                fontSize: 14,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: readerTheme.background,
                                minimumSize: const Size(64, 50),
                              ),
                              onPressed: () => _finishBook(book),
                              icon: Icon(
                                completed
                                    ? Icons.replay_rounded
                                    : Icons.celebration_rounded,
                                size: 20,
                              ),
                              label: Text(
                                completed
                                    ? 'احتفِ مجددًا'
                                    : 'أتممت القراءة',
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: readerTheme.foreground,
                              ),
                              onPressed: () {
                                _scrollController.animateTo(
                                  0,
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                              icon: const Icon(
                                Icons.vertical_align_top_rounded,
                                size: 18,
                              ),
                              label: const Text('العودة إلى بداية الكتاب'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'نهاية الكتاب • مكتبة الأدب العربي',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: readerTheme.muted.withValues(alpha: 0.75),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: readerTheme.background.withValues(alpha: 0.97),
                border: Border(
                  bottom: BorderSide(
                    color: readerTheme.muted.withValues(alpha: 0.16),
                  ),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'رجوع',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              color: readerTheme.foreground,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  book.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: readerTheme.foreground,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${book.author} • ${percentLabel(_progress)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: readerTheme.muted,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                  ),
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
                              controller.toggleFavorite(book.id);
                            },
                            icon: Icon(
                              favorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: favorite ? accent : readerTheme.foreground,
                            ),
                          ),
                          IconButton(
                            tooltip: 'إعدادات القراءة',
                            onPressed: () => showReaderSettingsSheet(context),
                            icon: Text(
                              'Aa',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                color: readerTheme.foreground,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'الفصول والخيارات',
                            onPressed: () => _openChapters(book),
                            icon: Icon(
                              Icons.format_list_bulleted_rounded,
                              color: readerTheme.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    LinearProgressIndicator(
                      value: _progress,
                      minHeight: 3,
                      color: accent,
                      backgroundColor:
                          readerTheme.muted.withValues(alpha: 0.18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderMeta extends StatelessWidget {
  const _ReaderMeta({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Ornament extends StatelessWidget {
  const _Ornament({required this.color, this.symbol = '✦'});

  final Color color;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: color.withValues(alpha: 0.35),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            symbol,
            style: TextStyle(
              color: color,
              fontSize: symbol.length > 2 ? 13 : 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: color.withValues(alpha: 0.35),
          ),
        ),
      ],
    );
  }
}

class _ChapterBlock extends StatelessWidget {
  const _ChapterBlock({
    super.key,
    required this.chapter,
    required this.chapterNumber,
    required this.accent,
    required this.foreground,
    required this.muted,
    required this.textStyle,
    required this.headingFontFallback,
    required this.textAlign,
  });

  final BookChapter chapter;
  final int chapterNumber;
  final Color accent;
  final Color foreground;
  final Color muted;
  final TextStyle textStyle;
  final List<String> headingFontFallback;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final paragraphs = chapter.body
        .split(RegExp(r'\n\s*\n'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الفصل ${arDigits(chapterNumber)}',
          style: TextStyle(
            color: accent,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          chapter.title,
          textAlign: TextAlign.start,
          style: TextStyle(
            color: foreground,
            fontSize: textStyle.fontSize! + 3,
            height: 1.45,
            fontWeight: FontWeight.w800,
            fontFamilyFallback:
                headingFontFallback.isEmpty ? null : headingFontFallback,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 48,
          height: 2.5,
          alignment: Alignment.centerRight,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 18),
        for (final paragraph in paragraphs)
          Padding(
            padding: EdgeInsets.only(bottom: textStyle.fontSize! * 0.85),
            child: Text(
              paragraph,
              textAlign: textAlign,
              textDirection: TextDirection.rtl,
              style: textStyle,
            ),
          ),
      ],
    );
  }
}

class _ReaderMenuSheet extends StatelessWidget {
  const _ReaderMenuSheet({
    required this.book,
    required this.scrollController,
    required this.onChapterTap,
  });

  final Book book;
  final ScrollController scrollController;
  final ValueChanged<int> onChapterTap;

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final downloaded = controller.isDownloaded(book.id);

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('الفصول', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          '${arDigits(book.chapters.length)} فصول • ${formatReadingMinutes(book.readingMinutes)} قراءة',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < book.chapters.length; i++) ...[
                if (i > 0) Divider(height: 1, color: colors.outlineVariant),
                ListTile(
                  onTap: () => onChapterTap(i),
                  leading: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      arDigits(i + 1),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    book.chapters[i].title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_left_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                onTap: () {
                  HapticFeedback.selectionClick();
                  controller.toggleDownload(book.id);
                },
                leading: Icon(
                  downloaded
                      ? Icons.offline_pin_rounded
                      : Icons.download_for_offline_outlined,
                  color: downloaded ? colors.primary : colors.onSurfaceVariant,
                ),
                title: Text(
                  downloaded
                      ? 'محفوظ للقراءة دون اتصال'
                      : 'تحميل للقراءة دون اتصال',
                ),
                trailing: Icon(
                  downloaded
                      ? Icons.check_circle_rounded
                      : Icons.add_circle_outline_rounded,
                  color: downloaded ? colors.primary : colors.onSurfaceVariant,
                ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              ListTile(
                onTap: () {
                  HapticFeedback.selectionClick();
                  controller.toggleFavorite(book.id);
                },
                leading: Icon(
                  controller.isFavorite(book.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: controller.isFavorite(book.id)
                      ? colors.tertiary
                      : colors.onSurfaceVariant,
                ),
                title: Text(
                  controller.isFavorite(book.id)
                      ? 'إزالة من المفضلة'
                      : 'إضافة إلى المفضلة',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
