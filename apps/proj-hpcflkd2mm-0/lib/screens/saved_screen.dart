import 'package:flutter/material.dart';

import '../catalog.dart';
import '../controller.dart';
import '../models.dart';
import '../widgets/common.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onBrowse,
    required this.onOpenPage,
  });

  final FastBrowserController controller;
  final VoidCallback onBrowse;
  final ValueChanged<String> onOpenPage;

  @override
  Widget build(BuildContext context) {
    final entries = controller.bookmarks;
    if (entries.isEmpty) {
      return EmptyState(
        icon: Icons.bookmark_border_rounded,
        title: 'Saved pages live here',
        message:
            'Tap Save on any page and it will wait for you here, ready when you are.',
        actionLabel: 'Browse pages',
        actionIcon: Icons.explore_outlined,
        onAction: onBrowse,
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entries.length == 1
                        ? '1 saved page'
                        : '${entries.length} saved pages',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final entry in entries)
                    Builder(
                      builder: (context) {
                        final page = PageCatalog.byId(entry.pageId);
                        if (page == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SavedCard(
                            page: page,
                            onOpen: () => onOpenPage(page.id),
                            onRemove: () => removeSavedWithUndo(
                              context,
                              controller,
                              page.id,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({
    required this.page,
    required this.onOpen,
    required this.onRemove,
  });

  final WebPage page;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = toneColors(scheme, page.tone);
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiBadge(
                emoji: page.emoji,
                size: 48,
                background: tone.background,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${page.siteName} · ${page.category}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      page.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      page.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove from saved',
                onPressed: onRemove,
                icon: const Icon(Icons.bookmark_remove_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
