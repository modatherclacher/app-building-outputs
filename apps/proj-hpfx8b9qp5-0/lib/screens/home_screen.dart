import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenSources,
  });

  final NewsState state;
  final VoidCallback onOpenSources;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;
  bool _started = false;
  bool _preparing = true;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _preparing = false);
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _preparing = false;
    } else {
      _introController.forward();
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  void _openArticle(String articleId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(state: widget.state, articleId: articleId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final now = DateTime.now();
    return CustomScrollView(
      key: const PageStorageKey<String>('home-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: PageWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: _HomeTopBar(state: widget.state, now: now),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: PageWidth(
            child: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _preparing
                  ? const _HomeSkeleton(key: ValueKey<String>('home-skeleton'))
                  : _HomeReady(
                      key: const ValueKey<String>('home-ready'),
                      state: widget.state,
                      now: now,
                      onOpenSources: widget.onOpenSources,
                      onOpenArticle: _openArticle,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({required this.state, required this.now});

  final NewsState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        const ExcludeSemantics(child: BriefMark(size: 44)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'موجز',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                arabicDate(now),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'إعدادات القراءة',
          child: Tooltip(
            message: 'إعدادات القراءة',
            excludeFromSemantics: true,
            child: Material(
              color: scheme.surfaceContainerLowest,
              shape: CircleBorder(
                side: BorderSide(color: scheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  HapticFeedback.selectionClick();
                  showReadingSettingsSheet(context, state);
                },
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.tune_rounded,
                    size: 22,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SkeletonBox(width: 200, height: 36, radius: 10),
          const SizedBox(height: 12),
          const _SkeletonBox(width: double.infinity, height: 16, radius: 8),
          const SizedBox(height: 8),
          const _SkeletonBox(width: 230, height: 16, radius: 8),
          const SizedBox(height: 20),
          const Row(
            children: [
              _SkeletonBox(width: 86, height: 48, radius: 24),
              SizedBox(width: 8),
              _SkeletonBox(width: 74, height: 48, radius: 24),
              SizedBox(width: 8),
              _SkeletonBox(width: 74, height: 48, radius: 24),
            ],
          ),
          const SizedBox(height: 20),
          const _SkeletonBox(width: double.infinity, height: 390, radius: 28),
          const SizedBox(height: 26),
          const _SkeletonBox(width: 150, height: 24, radius: 8),
          const SizedBox(height: 14),
          const _SkeletonBox(width: double.infinity, height: 128, radius: 20),
          const SizedBox(height: 12),
          const _SkeletonBox(width: double.infinity, height: 128, radius: 20),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _HomeReady extends StatelessWidget {
  const _HomeReady({
    super.key,
    required this.state,
    required this.now,
    required this.onOpenSources,
    required this.onOpenArticle,
  });

  final NewsState state;
  final DateTime now;
  final VoidCallback onOpenSources;
  final void Function(String articleId) onOpenArticle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabledArticles = state.enabledArticles;
    final lead = state.leadArticle;
    final enabledSources = state.enabledSources;
    final subtitle = enabledArticles.isEmpty
        ? 'لا توجد مصادر مفعّلة بعد.'
        : '${storyCountLabel(enabledArticles.length)} من ${sourceCountLabel(enabledSources.length)}، مختصرة لتناسب وقتك.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingFor(now),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 30,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        if (enabledArticles.isEmpty || lead == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 32),
            child: EditorialEmptyState(
              icon: Icons.auto_stories_outlined,
              title: 'موجزك فارغ الآن',
              message:
                  'اختر مصدرًا واحدًا على الأقل، وسنجهّز لك خلاصة اليوم تلقائيًا.',
              ctaLabel: 'اختر مصادرك',
              ctaIcon: Icons.layers_rounded,
              onCta: onOpenSources,
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: _CategoryFilterRow(state: state),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: _DailyBriefCard(
              key: const Key('home-hero'),
              state: state,
              lead: lead,
              onOpen: () => onOpenArticle(lead.id),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
            child: _FeedHeader(
              category: state.selectedCategory,
              count: state.visibleArticles.length,
            ),
          ),
          if (state.visibleArticles.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: _TopicEmpty(
                category: state.selectedCategory,
                onShowAll: () {
                  HapticFeedback.selectionClick();
                  state.setCategory(null);
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  for (final article in state.visibleArticles)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StoryCard(
                        state: state,
                        article: article,
                        onOpen: () => onOpenArticle(article.id),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  BriefMark(
                    size: 22,
                    background: Colors.transparent,
                    foreground: scheme.onSurfaceVariant,
                    accent: scheme.secondary,
                  ),
                  Text(
                    'موجزك اليوم، مختصر بعناية',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryFilterRow extends StatelessWidget {
  const _CategoryFilterRow({required this.state});

  final NewsState state;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _FilterChip(
            label: 'الكل',
            selected: state.selectedCategory == null,
            onTap: () {
              HapticFeedback.selectionClick();
              state.setCategory(null);
            },
          ),
          for (final category in NewsCategory.values) ...[
            const SizedBox(width: 8),
            _FilterChip(
              label: category.label,
              selected: state.selectedCategory == category,
              onTap: () {
                HapticFeedback.selectionClick();
                state.setCategory(category);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'تصنيف $label',
      child: ExcludeSemantics(
        child: Material(
          color: selected ? scheme.primary : scheme.surfaceContainerLowest,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: scheme.onPrimary,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedHeader extends StatelessWidget {
  const _FeedHeader({required this.category, required this.count});

  final NewsCategory? category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title =
        category == null ? 'أبرز الأخبار' : 'أخبار ${category!.label}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(
            storyCountLabel(count),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyBriefCard extends StatelessWidget {
  const _DailyBriefCard({
    super.key,
    required this.state,
    required this.lead,
    required this.onOpen,
  });

  final NewsState state;
  final NewsArticle lead;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extras = theme.extension<AppColors>() ?? AppColors.light;
    final source = state.sourceFor(lead.sourceId);
    final saved = state.isSaved(lead.id);
    final isLastPoint = lead.briefPoints.length - 1;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [extras.heroStart, extras.heroEnd],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: extras.heroStart.withValues(
              alpha: theme.brightness == Brightness.light ? 0.22 : 0.4,
            ),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            top: -70,
            start: -60,
            child: _HeroRing(
              size: 220,
              color: extras.heroOn.withValues(alpha: 0.07),
            ),
          ),
          PositionedDirectional(
            bottom: -90,
            end: -70,
            child: _HeroRing(
              size: 240,
              color: extras.heroOn.withValues(alpha: 0.05),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BriefMark(
                      size: 28,
                      background: Colors.transparent,
                      foreground: extras.heroOn,
                      accent: extras.heroAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'موجزك اليوم',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: extras.heroOn,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _HeroTimePill(text: minutesLabel(lead.readMinutes)),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: extras.heroOn.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            child: Text(
                              source.emoji,
                              textScaler: TextScaler.noScaling,
                              style: const TextStyle(fontSize: 14, height: 1),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            source.name,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: extras.heroOn,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      lead.timeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: extras.heroOnMuted,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  lead.title,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: extras.heroOn,
                    fontSize: 27,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lead.dek,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: extras.heroOnMuted,
                    fontSize: 15,
                    height: 1.6,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 18),
                Divider(
                  color: extras.heroOn.withValues(alpha: 0.14),
                  height: 1,
                  thickness: 1,
                ),
                const SizedBox(height: 16),
                Text(
                  'خلاصة في ثلاث نقاط',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: extras.heroOn,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < lead.briefPoints.length; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: i == isLastPoint ? 0 : 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(
                            minWidth: 26,
                            minHeight: 26,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: i == isLastPoint
                                ? extras.heroAccent
                                : extras.heroOn.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            toArabicDigits(i + 1),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: i == isLastPoint
                                  ? extras.heroOnAccent
                                  : extras.heroOn,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            lead.briefPoints[i],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: extras.heroOn,
                              fontSize: 13.8,
                              height: 1.58,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onOpen,
                        style: FilledButton.styleFrom(
                          backgroundColor: extras.heroAccent,
                          foregroundColor: extras.heroOnAccent,
                          minimumSize: const Size(0, 52),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          textStyle: theme.textTheme.labelLarge?.copyWith(
                            color: extras.heroOnAccent,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        icon: const Icon(Icons.auto_stories_rounded, size: 20),
                        label: const Text('اقرأ الموجز'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    BookmarkButton(
                      saved: saved,
                      hero: true,
                      size: 52,
                      onPressed: () => state.toggleSaved(lead.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroTimePill extends StatelessWidget {
  const _HeroTimePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extras = theme.extension<AppColors>() ?? AppColors.light;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: extras.heroOn.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 15, color: extras.heroOn),
          const SizedBox(width: 5),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: extras.heroOn,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroRing extends StatelessWidget {
  const _HeroRing({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 1.2),
        ),
      ),
    );
  }
}

class _TopicEmpty extends StatelessWidget {
  const _TopicEmpty({required this.category, required this.onShowAll});

  final NewsCategory? category;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final title = category == null
        ? 'لا توجد أخبار اليوم'
        : 'لا توجد أخبار في ${category!.label} اليوم';
    return EditorialEmptyState(
      icon: Icons.search_off_rounded,
      title: title,
      message:
          'قد تكون مصادر هذا التصنيف متوقفة الآن. جرّب تصنيفًا آخر أو عد إلى كل الأخبار.',
      ctaLabel: 'اعرض كل الأخبار',
      ctaIcon: Icons.grid_view_rounded,
      onCta: onShowAll,
    );
  }
}
