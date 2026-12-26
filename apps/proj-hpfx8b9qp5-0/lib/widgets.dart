import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'format.dart';
import 'models.dart';
import 'state.dart';
import 'theme.dart';

const double kPageMaxWidth = 640;

class PageWidth extends StatelessWidget {
  const PageWidth({
    super.key,
    required this.child,
    this.maxWidth = kPageMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class BriefMark extends StatelessWidget {
  const BriefMark({
    super.key,
    this.size = 44,
    this.background,
    this.foreground,
    this.accent,
  });

  final double size;
  final Color? background;
  final Color? foreground;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final extras = Theme.of(context).extension<AppColors>() ?? AppColors.light;
    final bg = background ?? extras.heroStart;
    final fg = foreground ?? extras.heroOn;
    final accentColor = accent ?? extras.heroAccent;
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: CustomPaint(
          painter: _BriefMarkPainter(foreground: fg, accent: accentColor),
        ),
      ),
    );
  }
}

class _BriefMarkPainter extends CustomPainter {
  const _BriefMarkPainter({required this.foreground, required this.accent});

  final Color foreground;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final thickness = side * 0.125;
    final right = side * 0.82;
    final widths = [0.46, 0.64, 0.32];
    final centers = [0.27, 0.5, 0.73];
    for (var i = 0; i < 3; i++) {
      final width = side * widths[i];
      final rect = Rect.fromLTWH(
        right - width,
        side * centers[i] - thickness / 2,
        width,
        thickness,
      );
      final paint = Paint()..color = i == 2 ? accent : foreground;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(thickness / 2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BriefMarkPainter oldDelegate) {
    return oldDelegate.foreground != foreground || oldDelegate.accent != accent;
  }
}

class SpringBounce extends StatefulWidget {
  const SpringBounce({
    super.key,
    required this.trigger,
    required this.child,
    this.strength = 0.24,
  });

  final Object? trigger;
  final Widget child;
  final double strength;

  @override
  State<SpringBounce> createState() => _SpringBounceState();
}

class _SpringBounceState extends State<SpringBounce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _scale = _buildScale();

  Animation<double> _buildScale() {
    final s = widget.strength;
    return TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 1 + s,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 32,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1 + s,
          end: 1 - s * 0.35,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1 - s * 0.35,
          end: 1 + s * 0.12,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 24,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1 + s * 0.12,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant SpringBounce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
      final reduceMotion =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (!reduceMotion) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      child: widget.child,
      builder: (context, child) {
        return Transform.scale(scale: _scale.value, child: child);
      },
    );
  }
}

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.saved,
    required this.onPressed,
    this.hero = false,
    this.size = 48,
  });

  final bool saved;
  final VoidCallback onPressed;
  final bool hero;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extras = theme.extension<AppColors>() ?? AppColors.light;
    final label = saved ? 'إزالة من المحفوظات' : 'حفظ القصة';

    final Color background;
    final Color border;
    final Color foreground;
    if (hero) {
      background =
          saved ? extras.heroAccent : extras.heroOn.withValues(alpha: 0.10);
      border =
          saved ? extras.heroAccent : extras.heroOn.withValues(alpha: 0.26);
      foreground = saved ? extras.heroOnAccent : extras.heroOn;
    } else {
      background = saved ? scheme.primary : scheme.surfaceContainerLowest;
      border = saved ? scheme.primary : scheme.outlineVariant;
      foreground = saved ? scheme.onPrimary : scheme.onSurfaceVariant;
    }

    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      toggled: saved,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              onPressed();
            },
            customBorder: RoundedRectangleBorder(borderRadius: radius),
            child: SizedBox(
              width: size,
              height: size,
              child: Center(
                child: SpringBounce(
                  trigger: saved,
                  strength: 0.28,
                  child: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 22,
                    color: foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryPill extends StatelessWidget {
  const CategoryPill({super.key, required this.category, this.compact = false});

  final NewsCategory category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = categoryPalette(category, theme.brightness);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: palette.onSoft,
      fontWeight: FontWeight.w700,
      fontSize: 11.5,
      height: 1.3,
    );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: RichText(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        text: TextSpan(text: category.label, style: style),
      ),
    );
  }
}

class CategoryArt extends StatelessWidget {
  const CategoryArt({
    super.key,
    required this.emoji,
    required this.category,
    this.size = 56,
    this.radius = 12,
    this.emojiSize,
  });

  final String emoji;
  final NewsCategory category;
  final double size;
  final double radius;
  final double? emojiSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = categoryPalette(category, theme.brightness);
    final start = Color.lerp(
      palette.soft,
      scheme.surfaceContainerLowest,
      0.35,
    )!;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [start, palette.soft],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.onSoft.withValues(alpha: 0.08)),
      ),
      child: ExcludeSemantics(
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: emojiSize ?? size * 0.5, height: 1),
        ),
      ),
    );
  }
}

class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({
    super.key,
    this.color,
    this.markColor,
    this.accentColor,
  });

  final Color? color;
  final Color? markColor;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lineColor = color ?? scheme.outlineVariant;
    return Row(
      children: [
        Expanded(child: Divider(color: lineColor, thickness: 1, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: BriefMark(
            size: 26,
            background: Colors.transparent,
            foreground: markColor ?? scheme.onSurfaceVariant,
            accent: accentColor ?? scheme.secondary,
          ),
        ),
        Expanded(child: Divider(color: lineColor, thickness: 1, height: 1)),
      ],
    );
  }
}

class FontStepButton extends StatelessWidget {
  const FontStepButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground =
        enabled ? scheme.onSurface : scheme.onSurface.withValues(alpha: 0.32);
    final radius = BorderRadius.circular(12);
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        child: ExcludeSemantics(
          child: Material(
            color: enabled
                ? scheme.surfaceContainerLowest
                : scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled
                  ? () {
                      HapticFeedback.selectionClick();
                      onTap();
                    }
                  : null,
              customBorder: RoundedRectangleBorder(borderRadius: radius),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EditorialEmptyState extends StatelessWidget {
  const EditorialEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.ctaLabel,
    this.ctaIcon,
    this.onCta,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? ctaLabel;
  final IconData? ctaIcon;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extras = theme.extension<AppColors>() ?? AppColors.light;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            width: 148,
            height: 124,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                PositionedDirectional(
                  top: 4,
                  start: 8,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: extras.heroAccent.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: 4,
                  end: 4,
                  child: BriefMark(size: 46),
                ),
                Icon(icon, size: 48, color: scheme.onPrimaryContainer),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(fontSize: 21),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.65,
            ),
          ),
        ),
        if (ctaLabel != null && onCta != null) ...[
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCta,
            icon: Icon(ctaIcon ?? Icons.auto_stories_rounded),
            label: Text(ctaLabel!),
          ),
        ],
      ],
    );
  }
}

class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.state,
    required this.article,
    required this.onOpen,
    this.onBookmarkToggle,
  });

  final NewsState state;
  final NewsArticle article;
  final VoidCallback onOpen;
  final VoidCallback? onBookmarkToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final source = state.sourceFor(article.sourceId);
    final read = state.isRead(article.id);
    final saved = state.isSaved(article.id);
    final radius = BorderRadius.circular(20);

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.72)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        customBorder: RoundedRectangleBorder(borderRadius: radius),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryArt(
                emoji: article.emoji,
                category: article.category,
                size: 58,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CategoryPill(category: article.category),
                        Text(
                          source.name,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: read
                            ? scheme.onSurface.withValues(alpha: 0.68)
                            : scheme.onSurface,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              minutesLabel(article.readMinutes),
                              style: theme.textTheme.labelSmall?.copyWith(
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          article.timeLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            height: 1.4,
                          ),
                        ),
                        if (read) const _ReadBadge(),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              BookmarkButton(
                saved: saved,
                onPressed:
                    onBookmarkToggle ?? () => state.toggleSaved(article.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadBadge extends StatelessWidget {
  const _ReadBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 13,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            'مقروءة',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(20);
    final foreground = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: 'المظهر: $label',
      child: ExcludeSemantics(
        child: Material(
          color:
              selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: RoundedRectangleBorder(borderRadius: radius),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 92),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 24,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: foreground,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 16,
                      color: selected ? scheme.primary : scheme.outline,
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

Future<void> showReadingSettingsSheet(BuildContext context, NewsState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ReadingSettingsSheet(state: state),
  );
}

class ReadingSettingsSheet extends StatelessWidget {
  const ReadingSettingsSheet({super.key, required this.state});

  final NewsState state;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom +
        MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: ListenableBuilder(
                listenable: state,
                builder: (context, _) {
                  final theme = Theme.of(context);
                  final scheme = theme.colorScheme;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'راحة القراءة',
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                          IconButton(
                            tooltip: 'إغلاق',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'اضبط المظهر وحجم الخط كما يناسب عينيك.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'المظهر',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ThemeChoice(
                              icon: Icons.brightness_auto_rounded,
                              label: 'تلقائي',
                              selected: state.themeMode == ThemeMode.system,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setThemeMode(ThemeMode.system);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ThemeChoice(
                              icon: Icons.light_mode_outlined,
                              label: 'فاتح',
                              selected: state.themeMode == ThemeMode.light,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setThemeMode(ThemeMode.light);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ThemeChoice(
                              icon: Icons.dark_mode_outlined,
                              label: 'داكن',
                              selected: state.themeMode == ThemeMode.dark,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setThemeMode(ThemeMode.dark);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'حجم النص في القارئ',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'نموذج للنص',
                                style: TextStyle(
                                  fontSize: state.readerFontSize,
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FontStepButton(
                              label: 'أ−',
                              tooltip: 'تصغير الخط',
                              enabled: state.canDecreaseReaderSize,
                              onTap: state.decreaseReaderSize,
                            ),
                            const SizedBox(width: 8),
                            FontStepButton(
                              label: 'أ+',
                              tooltip: 'تكبير الخط',
                              enabled: state.canIncreaseReaderSize,
                              onTap: state.increaseReaderSize,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Material(
                        color: scheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: state.comfortable
                                ? scheme.primary.withValues(alpha: 0.45)
                                : scheme.outlineVariant,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          value: state.comfortable,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            state.setComfortable(value);
                          },
                          title: Text(
                            'وضع القراءة المريح',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'ورق دافئ، سطور أكثر اتساعًا، ومساحة أهدأ للعين.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.55,
                              ),
                            ),
                          ),
                          secondary: Icon(
                            state.comfortable
                                ? Icons.check_circle_rounded
                                : Icons.auto_stories_outlined,
                            color: state.comfortable
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          contentPadding: const EdgeInsetsDirectional.only(
                            start: 14,
                            end: 8,
                            top: 6,
                            bottom: 6,
                          ),
                          tileColor: Colors.transparent,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('تم'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
