import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({
    super.key,
    required this.state,
    required this.onShowBrief,
  });

  final NewsState state;
  final VoidCallback onShowBrief;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabledCount = state.enabledSources.length;
    final totalCount = state.sources.length;

    return CustomScrollView(
      key: const PageStorageKey<String>('sources-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مصادرك',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 30,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'اختر من يكتب موجزك، وسيتغير موجز اليوم فورًا.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _SourcesSummary(
                        enabledCount: enabledCount,
                        totalCount: totalCount,
                      ),
                      if (enabledCount == 0) ...[
                        const SizedBox(height: 12),
                        const _NoSourcesBanner(),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Column(
                    children: [
                      for (final source in state.sources)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SourceCard(state: state, source: source),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: enabledCount == 0 ? null : onShowBrief,
                          icon: const Icon(Icons.auto_stories_rounded),
                          label: const Text('اعرض موجزي'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        enabledCount == 0
                            ? 'فعّل مصدرًا واحدًا على الأقل لتظهر قصصك في الرئيسية.'
                            : 'كل تعديل هنا يظهر فورًا في موجز اليوم.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SourcesSummary extends StatelessWidget {
  const _SourcesSummary({required this.enabledCount, required this.totalCount});

  final int enabledCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.72),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.layers_rounded,
              size: 22,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المصادر المفعّلة',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: toArabicDigits(enabledCount)),
                      TextSpan(
                        text: ' من ${toArabicDigits(totalCount)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoSourcesBanner extends StatelessWidget {
  const _NoSourcesBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extras = theme.extension<AppColors>() ?? AppColors.light;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: extras.warningSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: extras.onWarningSurface.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: extras.onWarningSurface,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'لا يوجد مصدر مفعّل. شغّل مصدرًا واحدًا على الأقل لتعود قصصك إلى الرئيسية.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: extras.onWarningSurface,
                fontWeight: FontWeight.w600,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.state, required this.source});

  final NewsState state;
  final NewsSource source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = state.isSourceEnabled(source.id);
    final count = state.articleCountForSource(source.id);
    final radius = BorderRadius.circular(20);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    void toggle() {
      HapticFeedback.selectionClick();
      state.toggleSource(source.id);
    }

    return Semantics(
      button: true,
      toggled: enabled,
      label:
          '${source.name}. ${source.tagline}. ${enabled ? 'المصدر مفعّل' : 'المصدر متوقف'}',
      child: ExcludeSemantics(
        child: Material(
          color: scheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: enabled
                  ? scheme.primary.withValues(alpha: 0.32)
                  : scheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: toggle,
            customBorder: RoundedRectangleBorder(borderRadius: radius),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AnimatedOpacity(
                      opacity: enabled ? 1 : 0.6,
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CategoryArt(
                            emoji: source.emoji,
                            category: source.focus,
                            size: 52,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  source.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  source.tagline,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.55,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    CategoryPill(
                                      category: source.focus,
                                      compact: true,
                                    ),
                                    Text(
                                      storyCountLabel(count),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IgnorePointer(
                        child: Switch(value: enabled, onChanged: (_) {}),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        enabled ? 'مفعّل' : 'متوقف',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: enabled
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ],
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
