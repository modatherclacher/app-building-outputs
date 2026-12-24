import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../widgets/celebration_dialog.dart';
import '../widgets/common.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.book,
    this.initialPage = 0,
  });

  final Book book;
  final int initialPage;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final PageController _controller;
  late int _pageIndex;

  int get _pageCount =>
      widget.book.pages.isEmpty ? 1 : widget.book.pages.length;

  @override
  void initState() {
    super.initState();
    _pageIndex = widget.initialPage.clamp(0, _pageCount - 1);
    _controller = PageController(initialPage: _pageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) LibraryScope.read(context).openBook(widget.book.id);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _pageIndex = index);
    LibraryScope.read(context).savePage(widget.book.id, index);
    HapticFeedback.selectionClick();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _pageCount) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishBook() async {
    final store = LibraryScope.read(context);
    store.markCompleted(widget.book.id);
    HapticFeedback.mediumImpact();
    await showCelebrationDialog(
      context,
      widget.book,
      onExplore: () {
        Navigator.of(context).popUntil((route) => route.isFirst);
        store.setTab(0);
      },
    );
  }

  void _restartBook() {
    LibraryScope.read(context).restartBook(widget.book.id);
    _controller.jumpToPage(0);
    setState(() => _pageIndex = 0);
    HapticFeedback.selectionClick();
  }

  void _toggleFavorite() {
    final store = LibraryScope.read(context);
    final wasFavorite = store.isFavorite(widget.book.id);
    store.toggleFavorite(widget.book.id);
    HapticFeedback.selectionClick();
    showAppSnack(
      context,
      wasFavorite ? 'أُزيل الكتاب من المفضلة' : 'أُضيف الكتاب إلى المفضلة',
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isFavorite = store.isFavorite(widget.book.id);
    final isCompleted = store.isCompleted(widget.book.id);
    final pageIndex = _pageIndex.clamp(0, _pageCount - 1);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              'صفحة ${arabicDigits(pageIndex + 1)} من ${arabicDigits(_pageCount)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
            onPressed: _toggleFavorite,
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? scheme.tertiary : null,
            ),
          ),
          IconButton(
            tooltip: 'إعدادات القراءة',
            onPressed: () => showReaderSettings(context),
            icon: const Icon(Icons.text_fields_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pageCount,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                return _ReaderPage(
                  book: widget.book,
                  pageIndex: index,
                  totalPages: _pageCount,
                  isCompleted: isCompleted,
                  onFinish: _finishBook,
                  onRestart: _restartBook,
                );
              },
            ),
          ),
          _ReaderBottomBar(
            pageIndex: pageIndex,
            totalPages: _pageCount,
            onPrevious: pageIndex > 0 ? () => _goTo(pageIndex - 1) : null,
            onNext:
                pageIndex < _pageCount - 1 ? () => _goTo(pageIndex + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _ReaderPage extends StatelessWidget {
  const _ReaderPage({
    required this.book,
    required this.pageIndex,
    required this.totalPages,
    required this.isCompleted,
    required this.onFinish,
    required this.onRestart,
  });

  final Book book;
  final int pageIndex;
  final int totalPages;
  final bool isCompleted;
  final VoidCallback onFinish;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pageText = book.pages.isEmpty ? '' : book.pages[pageIndex];
    final isLast = pageIndex == totalPages - 1;
    const fallback = [
      'Noto Naskh Arabic',
      'Amiri',
      'Geeza Pro',
      'Tahoma',
      'Arial',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pageIndex == 0) ...[
                const SizedBox(height: 12),
                Text(
                  book.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${book.author} • ${book.category}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const _Ornament(),
              const SizedBox(height: 22),
              SelectableText(
                pageText,
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: store.readerFont.family,
                  fontFamilyFallback: fallback,
                  fontSize: store.readerFontSize,
                  height: store.readerLineHeight,
                  color: scheme.onSurface,
                  letterSpacing: 0.1,
                ),
              ),
              if (isLast) ...[
                const SizedBox(height: 32),
                _FinishCard(
                  book: book,
                  isCompleted: isCompleted,
                  onFinish: onFinish,
                  onRestart: onRestart,
                ),
              ],
              const SizedBox(height: 22),
              Text(
                arabicDigits(pageIndex + 1),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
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

class _Ornament extends StatelessWidget {
  const _Ornament();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 1,
          color: scheme.outlineVariant,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 14,
            color: scheme.primary,
          ),
        ),
        Container(
          width: 44,
          height: 1,
          color: scheme.outlineVariant,
        ),
      ],
    );
  }
}

class _FinishCard extends StatelessWidget {
  const _FinishCard({
    required this.book,
    required this.isCompleted,
    required this.onFinish,
    required this.onRestart,
  });

  final Book book;
  final bool isCompleted;
  final VoidCallback onFinish;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Icon(
            isCompleted
                ? Icons.workspace_premium_rounded
                : Icons.auto_awesome_rounded,
            size: 42,
            color: scheme.primary,
          ),
          const SizedBox(height: 10),
          Text(
            isCompleted ? 'أتممت هذا الكتاب' : 'وصلت إلى الخاتمة',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            isCompleted
                ? 'يمكنك إعادة القراءة في أي وقت، أو اختيار كتاب جديد من المكتبة.'
                : 'اضغط الزر لتسجيل إنجازك والاحتفال بإنهاء الكتاب.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (isCompleted)
            OutlinedButton.icon(
              onPressed: onRestart,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('أعد القراءة من البداية'),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onFinish,
                icon: const Icon(Icons.celebration_outlined),
                label: const Text('أنهيت الكتاب'),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReaderBottomBar extends StatelessWidget {
  const _ReaderBottomBar({
    required this.pageIndex,
    required this.totalPages,
    required this.onPrevious,
    required this.onNext,
  });

  final int pageIndex;
  final int totalPages;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = totalPages <= 0 ? 0.0 : (pageIndex + 1) / totalPages;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  TextButton(
                    onPressed: onPrevious,
                    child: const Text('السابق'),
                  ),
                  Expanded(
                    child: Text(
                      'صفحة ${arabicDigits(pageIndex + 1)} من ${arabicDigits(totalPages)}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onNext,
                    child: const Text('التالي'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showReaderSettings(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final store = LibraryScope.of(sheetContext);
      final theme = Theme.of(sheetContext);
      final scheme = theme.colorScheme;
      const fallback = [
        'Noto Naskh Arabic',
        'Amiri',
        'Geeza Pro',
        'Tahoma',
        'Arial',
      ];
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'إعدادات القراءة',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text('حجم الخط', style: theme.textTheme.titleSmall),
                  const Spacer(),
                  Text(
                    arabicDigits(store.readerFontSize.round()),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: store.readerFontSize.clamp(16, 30),
                min: 16,
                max: 30,
                divisions: 14,
                label: arabicDigits(store.readerFontSize.round()),
                onChanged: store.setReaderFontSize,
              ),
              const SizedBox(height: 8),
              Text('نوع الخط', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<ReaderFont>(
                showSelectedIcon: false,
                segments: [
                  for (final font in ReaderFont.values)
                    ButtonSegment<ReaderFont>(
                      value: font,
                      label: Text(font.label),
                      icon: Icon(
                        font == ReaderFont.naskh
                            ? Icons.menu_book_outlined
                            : Icons.notes_rounded,
                      ),
                    ),
                ],
                selected: {store.readerFont},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty)
                    store.setReaderFont(selection.first);
                },
              ),
              const SizedBox(height: 18),
              Text('تباعد الأسطر', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in const [
                    (1.6, 'مريح'),
                    (1.9, 'متوسط'),
                    (2.2, 'واسع'),
                  ])
                    ChoiceChip(
                      label: Text(option.$2),
                      selected:
                          (store.readerLineHeight - option.$1).abs() < 0.05,
                      onSelected: (_) => store.setReaderLineHeight(option.$1),
                    ),
                ],
              ),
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
                child: Text(
                  'هكذا سيبدو النص داخل الكتاب. يمكنك تغيير الإعدادات في أي وقت، وستُحفظ لقارئك.',
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: store.readerFont.family,
                    fontFamilyFallback: fallback,
                    fontSize: store.readerFontSize.clamp(16, 24).toDouble(),
                    height: store.readerLineHeight,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
