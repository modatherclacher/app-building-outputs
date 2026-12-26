import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.state, required this.articleId});

  final NewsState state;
  final String articleId;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.state.markRead(widget.articleId);
      }
    });
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final max = position.maxScrollExtent;
    if (max <= 0) {
      _progress.value = 0;
      return;
    }
    _progress.value = (position.pixels / max).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _goBack() {
    Navigator.of(context).maybePop();
  }

  List<Widget> _buildBody({
    required NewsArticle article,
    required NewsSource source,
    required ThemeData theme,
    required ColorScheme scheme,
    required Color inkColor,
    required Color mutedColor,
    required double baseSize,
    required double lineHeight,
    required bool comfort,
  }) {
    final widgets = <Widget>[];
    final bodyStyle = TextStyle(
      fontSize: baseSize,
      height: lineHeight,
      fontWeight: FontWeight.w400,
      color: inkColor,
    );
    for (var i = 0; i < article.paragraphs.length; i++) {
      widgets.add(Text(article.paragraphs[i], style: bodyStyle));
      if (i == 1 && article.quote != null) {
        widgets.add(const SizedBox(height: 22));
        widgets.add(
          Container(
            padding: const EdgeInsetsDirectional.only(start: 16),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: scheme.secondary, width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '«${article.quote}»',
                  style: TextStyle(
                    fontSize: baseSize + 2,
                    height: comfort ? 1.8 : 1.65,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'من موجز ${source.name}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: mutedColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      widgets.add(
        SizedBox(height: i == article.paragraphs.length - 1 ? 0 : 20),
      );
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final extras = theme.extension<AppColors>() ?? AppColors.light;
        final article = widget.state.articleFor(widget.articleId);
        if (article == null) {
          return _MissingArticle(onBack: _goBack);
        }

        final brightness = theme.brightness;
        final isLight = brightness == Brightness.light;
        final comfort = widget.state.comfortable;
        final pageColor = comfort
            ? (isLight ? extras.readerWarmLight : extras.readerWarmDark)
            : scheme.surface;
        final inkColor = comfort
            ? (isLight ? extras.readerInkWarmLight : extras.readerInkWarmDark)
            : scheme.onSurface;
        final mutedColor = comfort
            ? (isLight
                ? extras.readerMutedWarmLight
                : extras.readerMutedWarmDark)
            : scheme.onSurfaceVariant;
        final source = widget.state.sourceFor(article.sourceId);
        final palette = categoryPalette(article.category, brightness);
        final baseSize = widget.state.readerFontSize;
        final lineHeight = comfort ? 2.0 : 1.8;
        final saved = widget.state.isSaved(article.id);

        return Scaffold(
          backgroundColor: pageColor,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _ReaderTopBar(
                  source: source,
                  article: article,
                  progress: _progress,
                  onBack: _goBack,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(bottom: 28),
                    child: PageWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                            child: _ArticleArt(
                              emoji: article.emoji,
                              palette: palette,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    CategoryPill(category: article.category),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.schedule_rounded,
                                          size: 15,
                                          color: mutedColor,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          minutesLabel(article.readMinutes),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: mutedColor,
                                            fontWeight: FontWeight.w600,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      article.timeLabel,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: mutedColor,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  article.title,
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    fontSize: 30,
                                    height: 1.32,
                                    fontWeight: FontWeight.w800,
                                    color: inkColor,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  article.dek,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 17,
                                    height: 1.6,
                                    fontWeight: FontWeight.w500,
                                    color: mutedColor,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    BriefMark(
                                      size: 26,
                                      background: Colors.transparent,
                                      foreground: inkColor.withValues(
                                        alpha: 0.55,
                                      ),
                                      accent: scheme.secondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'تحرير ${source.name}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: mutedColor,
                                          fontWeight: FontWeight.w700,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 22),
                                OrnamentDivider(
                                  color: inkColor.withValues(alpha: 0.14),
                                  markColor: inkColor.withValues(alpha: 0.55),
                                  accentColor: scheme.secondary,
                                ),
                                const SizedBox(height: 24),
                                ..._buildBody(
                                  article: article,
                                  source: source,
                                  theme: theme,
                                  scheme: scheme,
                                  inkColor: inkColor,
                                  mutedColor: mutedColor,
                                  baseSize: baseSize,
                                  lineHeight: lineHeight,
                                  comfort: comfort,
                                ),
                                const SizedBox(height: 6),
                                Center(
                                  child: Column(
                                    children: [
                                      BriefMark(
                                        size: 34,
                                        background: Colors.transparent,
                                        foreground: inkColor.withValues(
                                          alpha: 0.55,
                                        ),
                                        accent: scheme.secondary,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'انتهى الموجز',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: mutedColor,
                                          fontWeight: FontWeight.w700,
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
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _ReaderControlBar(
            state: widget.state,
            articleId: article.id,
            saved: saved,
          ),
        );
      },
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.source,
    required this.article,
    required this.progress,
    required this.onBack,
  });

  final NewsSource source;
  final NewsArticle article;
  final ValueListenable<double> progress;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
          child: PageWidth(
            child: Row(
              children: [
                _BackCircleButton(onTap: onBack),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      CategoryArt(
                        emoji: source.emoji,
                        category: source.focus,
                        size: 36,
                        radius: 12,
                        emojiSize: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              source.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              article.category.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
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
        ),
        ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (context, value, _) {
            return Semantics(
              label: 'تقدم القراءة',
              value: percentLabel(value),
              child: ExcludeSemantics(
                child: SizedBox(
                  height: 3,
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 3,
                    backgroundColor: Colors.transparent,
                    color: scheme.secondary,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _BackCircleButton extends StatelessWidget {
  const _BackCircleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'رجوع',
      child: Tooltip(
        message: 'رجوع',
        excludeFromSemantics: true,
        child: Material(
          color: scheme.surfaceContainerLowest,
          shape: CircleBorder(side: BorderSide(color: scheme.outlineVariant)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 22,
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticleArt extends StatelessWidget {
  const _ArticleArt({required this.emoji, required this.palette});

  final String emoji;
  final CategoryPalette palette;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final start = Color.lerp(
      palette.soft,
      scheme.surfaceContainerLowest,
      0.25,
    )!;
    return Container(
      height: 190,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [start, palette.soft],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.onSoft.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ArtRingsPainter(
                color: palette.onSoft.withValues(alpha: 0.10),
              ),
            ),
          ),
          ExcludeSemantics(
            child: Text(
              emoji,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 88, height: 1),
            ),
          ),
          PositionedDirectional(
            bottom: 16,
            end: 20,
            child: BriefMark(
              size: 32,
              background: Colors.transparent,
              foreground: palette.onSoft.withValues(alpha: 0.30),
              accent: palette.onSoft.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtRingsPainter extends CustomPainter {
  const _ArtRingsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final base = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final factor in [0.34, 0.52, 0.72]) {
      canvas.drawCircle(center, base * factor, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArtRingsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ReaderControlBar extends StatelessWidget {
  const _ReaderControlBar({
    required this.state,
    required this.articleId,
    required this.saved,
  });

  final NewsState state;
  final String articleId;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.8)),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(
              alpha: theme.brightness == Brightness.light ? 0.07 : 0.3,
            ),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: PageWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ComfortToggle(
                        selected: state.comfortable,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          state.toggleComfortable();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    FontStepButton(
                      label: 'أ−',
                      tooltip: 'تصغير الخط',
                      enabled: state.canDecreaseReaderSize,
                      onTap: state.decreaseReaderSize,
                    ),
                    const SizedBox(width: 6),
                    FontStepButton(
                      label: 'أ+',
                      tooltip: 'تكبير الخط',
                      enabled: state.canIncreaseReaderSize,
                      onTap: state.increaseReaderSize,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Semantics(
                  toggled: saved,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        state.toggleSaved(articleId);
                      },
                      icon: SpringBounce(
                        trigger: saved,
                        strength: 0.25,
                        child: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_add_outlined,
                        ),
                      ),
                      label: Text(saved ? 'محفوظة في المحفوظات' : 'احفظ القصة'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComfortToggle extends StatelessWidget {
  const _ComfortToggle({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(20);
    return Semantics(
      button: true,
      toggled: selected,
      label: 'وضع القراءة المريح',
      child: ExcludeSemantics(
        child: Material(
          color:
              selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: RoundedRectangleBorder(borderRadius: radius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.auto_stories_outlined,
                      size: 20,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'وضع مريح',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurface,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MissingArticle extends StatelessWidget {
  const _MissingArticle({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
              child: PageWidth(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _BackCircleButton(onTap: onBack),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: PageWidth(
                    child: EditorialEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'تعذّر فتح القصة',
                      message:
                          'لم نعد نجد هذه القصة في موجز اليوم. ربما تغيّر ترتيب المصادر أو أُزيلت من القائمة.',
                      ctaLabel: 'رجوع إلى موجزك',
                      ctaIcon: Icons.arrow_forward_rounded,
                      onCta: onBack,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
