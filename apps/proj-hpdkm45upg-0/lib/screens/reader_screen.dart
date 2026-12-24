import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/reader_settings_panel.dart';
import 'celebration_screen.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.state,
    required this.bookId,
    this.initialFraction,
    this.chapterHint,
  });

  final AppState state;
  final String bookId;
  final double? initialFraction;
  final String? chapterHint;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final List<_ReaderItem> _items;
  late final ScrollController _controller;
  int _totalChars = 0;

  double _fraction = 0;
  double _lastBuiltFraction = 0;
  double? _pendingTarget;
  bool _pendingRestoreNotice = false;
  bool _isJumping = false;
  int _restorePasses = 0;
  double _lastOffset = 0;
  double _userScrollDistance = 0;
  bool _autoCompleteArmed = false;
  bool _finishScheduled = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    widget.state.openBook(widget.bookId);
    final book = widget.state.bookById(widget.bookId);
    _items = book == null ? const <_ReaderItem>[] : _buildItems(book);
    _totalChars = 0;
    for (final item in _items) {
      _totalChars += item.text.length;
    }
    _controller = ScrollController()..addListener(_onScroll);

    if (widget.initialFraction != null) {
      var target = widget.initialFraction!.clamp(0.0, 0.97).toDouble();
      if (widget.chapterHint != null) {
        final chapterTarget = _chapterItemFraction(widget.chapterHint!);
        if (chapterTarget != null) {
          target = chapterTarget.clamp(0.0, 0.95).toDouble();
        }
      }
      _pendingTarget = target;
    } else if (!widget.state.isCompleted(widget.bookId) &&
        widget.state.rawProgress(widget.bookId) > 0.02) {
      _pendingTarget = widget.state
          .rawProgress(widget.bookId)
          .clamp(0.02, 0.97)
          .toDouble();
      _pendingRestoreNotice = true;
    }

    _fraction = _pendingTarget ?? 0;
    _lastBuiltFraction = _fraction;

    if (_pendingTarget != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreToTarget());
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.hasClients) return;
        _lastOffset = _controller.offset;
        if (_controller.position.maxScrollExtent <= 0 && _items.isNotEmpty) {
          setState(() {
            _fraction = 1;
            _lastBuiltFraction = 1;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.commitReadingProgress();
    });
    super.dispose();
  }

  List<_ReaderItem> _buildItems(Book book) {
    final items = <_ReaderItem>[];
    for (final chapter in book.chapters) {
      final title = chapter.title.trim();
      if (title.isNotEmpty) items.add(_ReaderItem(title, isHeading: true));
      final normalized = chapter.body.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      for (final rawLine in normalized.split('\n')) {
        final line = rawLine.trim();
        if (line.isEmpty) continue;
        final chunks = _splitLongLine(line).toList();
        for (var i = 0; i < chunks.length; i++) {
          items.add(
            _ReaderItem(chunks[i], isContinuation: i < chunks.length - 1),
          );
        }
      }
    }
    final hasBody = items.any((item) => !item.isHeading);
    if (!hasBody) {
      items.add(
        const _ReaderItem(
          'لا يحتوي هذا الكتاب على نص قابل للعرض حاليًا. جرّب إعادة استيراد الملف أو اختيار كتاب آخر من المكتبة.',
        ),
      );
    }
    items.add(_ReaderItem('نهاية «${book.title}»', isEnd: true));
    return items;
  }

  Iterable<String> _splitLongLine(String line) sync* {
    const limit = 640;
    var rest = line.trim();
    while (rest.length > limit) {
      var cut = rest.lastIndexOf(' ', limit);
      if (cut < limit ~/ 2) cut = limit;
      yield rest.substring(0, cut).trim();
      rest = rest.substring(cut).trim();
    }
    if (rest.isNotEmpty) yield rest;
  }

  double? _chapterItemFraction(String hint) {
    if (_totalChars <= 0) return null;
    var before = 0;
    for (final item in _items) {
      if (item.isHeading && item.text.trim() == hint.trim()) {
        return (before / _totalChars).clamp(0.0, 0.95).toDouble();
      }
      before += item.text.length;
    }
    return null;
  }

  void _restoreToTarget() {
    if (!mounted || _pendingTarget == null) return;
    if (!_controller.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreToTarget());
      return;
    }
    final position = _controller.position;
    final extent = position.maxScrollExtent;
    if (extent <= 0) {
      _pendingTarget = null;
      _restorePasses = 0;
      _lastOffset = position.pixels;
      _userScrollDistance = 0;
      _autoCompleteArmed = false;
      final actualFraction = _items.isEmpty ? 0.0 : 1.0;
      setState(() {
        _fraction = actualFraction;
        _lastBuiltFraction = actualFraction;
      });
      _showRestoreNoticeIfNeeded(actualFraction);
      return;
    }

    final desired =
        (_pendingTarget! * extent).clamp(0.0, extent).toDouble();
    if ((position.pixels - desired).abs() > 2 && _restorePasses < 3) {
      _restorePasses++;
      _isJumping = true;
      _controller.jumpTo(desired);
      _isJumping = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreToTarget());
      return;
    }

    _pendingTarget = null;
    _restorePasses = 0;
    _isJumping = false;
    _lastOffset = _controller.offset;
    _userScrollDistance = 0;
    _autoCompleteArmed = false;
    final actual =
        (_controller.offset / extent).clamp(0.0, 1.0).toDouble();
    widget.state.setReadingPosition(widget.bookId, actual);
    setState(() {
      _fraction = actual;
      _lastBuiltFraction = actual;
    });
    _showRestoreNoticeIfNeeded(actual);
  }

  void _showRestoreNoticeIfNeeded(double fraction) {
    if (!_pendingRestoreNotice) return;
    _pendingRestoreNotice = false;
    if (!mounted) return;
    final percent = arDigits((fraction * 100).round().toString());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تمت العودة إلى آخر موضع قراءة (٪$percent)'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _onScroll() {
    if (_isJumping || _pendingTarget != null) return;
    if (!_controller.hasClients) return;
    final position = _controller.position;
    if (!position.hasContentDimensions) return;

    final extent = position.maxScrollExtent;
    final pixels = position.pixels;
    final delta = (pixels - _lastOffset).abs();
    _lastOffset = pixels;
    _userScrollDistance += delta;

    final fraction = extent <= 0
        ? 1.0
        : (pixels / extent).clamp(0.0, 1.0).toDouble();

    if (!_autoCompleteArmed && extent > 0) {
      final threshold = math.min(128.0, extent * 0.5);
      if (_userScrollDistance >= threshold) _autoCompleteArmed = true;
    }

    widget.state.setReadingPosition(widget.bookId, fraction);

    if ((fraction - _lastBuiltFraction).abs() >= 0.004 ||
        (fraction >= 0.999 && _lastBuiltFraction < 0.999)) {
      _lastBuiltFraction = fraction;
      if (mounted) setState(() => _fraction = fraction);
    }

    if (_autoCompleteArmed &&
        extent > 0 &&
        fraction >= 0.985 &&
        !widget.state.isCompleted(widget.bookId) &&
        !_finishScheduled) {
      _finishScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _finishScheduled = false;
        _finishBook();
      });
    }
  }

  Future<void> _finishBook() async {
    if (_finishing) return;
    final book = widget.state.bookById(widget.bookId);
    if (book == null) return;
    if (widget.state.isCompleted(widget.bookId)) return;
    _finishing = true;
    final completedNow = widget.state.completeBook(widget.bookId);
    if (!completedNow) {
      _finishing = false;
      return;
    }
    HapticFeedback.mediumImpact();
    if (!mounted) {
      _finishing = false;
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => CelebrationScreen(state: widget.state, book: book),
      ),
    );
    _finishing = false;
    _finishScheduled = false;
  }

  void _openSettingsSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return AnimatedBuilder(
          animation: widget.state,
          builder: (_, __) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.tune_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'إعدادات القراءة',
                        style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ReaderSettingsPanel(state: widget.state),
              ],
            ),
          ),
        );
      },
    );
  }

  String _remainingLabel(Book book) {
    final fraction = _fraction.clamp(0.0, 1.0);
    if (fraction >= 0.999) return 'اكتمل';
    final remaining =
        math.max(1, (book.estimatedMinutes * (1 - fraction)).ceil());
    return 'متبقٍ ${formatMinutes(remaining)}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final book = widget.state.bookById(widget.bookId);
        if (book == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('القارئ')),
            body: EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'الكتاب غير متوفر',
              message: 'ربما أُزيل هذا الكتاب من مكتبتك.',
              actionLabel: 'رجوع',
              actionIcon: Icons.arrow_back_rounded,
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final readerTheme = widget.state.readerTheme;
        final favorite = widget.state.isFavorite(book.id);
        final overlayStyle = readerTheme == ReaderTheme.paper
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light;
        final fraction = _fraction.clamp(0.0, 1.0).toDouble();
        final percent = arDigits((fraction * 100).round().toString());

        return Scaffold(
          backgroundColor: readerTheme.background,
          appBar: AppBar(
            backgroundColor: readerTheme.background,
            foregroundColor: readerTheme.textColor,
            systemOverlayStyle: overlayStyle,
            title: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: readerTheme.textColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            actions: [
              IconButton(
                tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  widget.state.toggleFavorite(book.id);
                },
                icon: Icon(
                  favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: favorite ? readerTheme.accentColor : readerTheme.textColor,
                ),
              ),
              IconButton(
                tooltip: 'إعدادات القراءة',
                onPressed: _openSettingsSheet,
                icon: Icon(Icons.tune_rounded, color: readerTheme.textColor),
              ),
              const SizedBox(width: 4),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 3,
                color: readerTheme.accentColor,
                backgroundColor: readerTheme.textColor.withValues(alpha: 0.08),
              ),
            ),
          ),
          body: _items.isEmpty
              ? EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'لا يوجد نص للعرض',
                  message: 'هذا الكتاب لا يحتوي على فصول قابلة للقراءة.',
                  actionLabel: 'رجوع',
                  actionIcon: Icons.arrow_back_rounded,
                  onAction: () => Navigator.of(context).pop(),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ListView.builder(
                      controller: _controller,
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                      itemCount: _items.length,
                      itemBuilder: (context, index) =>
                          _buildItem(context, index, readerTheme, book),
                    ),
                  ),
                ),
          bottomNavigationBar: _items.isEmpty
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    color: readerTheme.background,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Row(
                      children: [
                        Text(
                          '٪$percent',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: readerTheme.accentColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: fraction,
                              minHeight: 4,
                              color: readerTheme.accentColor,
                              backgroundColor:
                                  readerTheme.textColor.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _remainingLabel(book),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: readerTheme.mutedColor,
                            fontSize: 11.5,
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

  Widget _buildItem(
    BuildContext context,
    int index,
    ReaderTheme readerTheme,
    Book book,
  ) {
    final item = _items[index];
    if (item.isEnd) {
      return _buildEndBlock(context, readerTheme, book);
    }

    final fontSize = widget.state.readerFontSize;
    final family = widget.state.readerFont.family;

    if (item.isHeading) {
      return Padding(
        padding: const EdgeInsets.only(top: 30, bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 3,
              decoration: BoxDecoration(
                color: readerTheme.accentColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.text,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: family,
                fontSize: (fontSize * 1.32).clamp(22.0, 42.0).toDouble(),
                fontWeight: FontWeight.w800,
                height: 1.45,
                color: readerTheme.accentColor,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: item.isContinuation ? 6 : 16),
      child: Text(
        item.text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontFamily: family,
          fontSize: fontSize,
          height: widget.state.readerLineHeight,
          color: readerTheme.textColor,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  Widget _buildEndBlock(
    BuildContext context,
    ReaderTheme readerTheme,
    Book book,
  ) {
    final theme = Theme.of(context);
    final completed = widget.state.isCompleted(book.id);
    final accent = readerTheme.accentColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 26, 8, 30),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            completed ? 'أتممتَ هذا الكتاب 🎉' : 'نهاية «${book.title}»',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: completed ? accent : readerTheme.textColor,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            completed
                ? 'يمكنك إعادة القراءة من البداية متى شئت، أو الاستماع إلى الكتاب إن كان متاحًا، وسيبقى الكتاب في قائمة المكتملة.'
                : 'شكرًا لقراءتك! إن وصلت إلى هنا فقد بلغت ختام الكتاب. اضغط «أنهيت الكتاب» لتحتفل بإنجازك.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: readerTheme.mutedColor,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 18),
          if (completed)
            OutlinedButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                _controller.animateTo(
                  0,
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                side: BorderSide(color: accent.withValues(alpha: 0.55)),
              ),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('إعادة القراءة من البداية'),
            )
          else
            TextButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                _finishBook();
              },
              style: TextButton.styleFrom(foregroundColor: accent),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('أنهيت الكتاب'),
            ),
        ],
      ),
    );
  }
}

class _ReaderItem {
  const _ReaderItem(
    this.text, {
    this.isHeading = false,
    this.isContinuation = false,
    this.isEnd = false,
  });

  final String text;
  final bool isHeading;
  final bool isContinuation;
  final bool isEnd;
}
