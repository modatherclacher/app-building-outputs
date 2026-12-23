import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../catalog.dart';
import '../controller.dart';
import '../models.dart';
import '../sheets.dart';
import '../widgets/common.dart';

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key, required this.controller});

  final FastBrowserController controller;

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  FastBrowserController get controller => widget.controller;

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _submit(String input) {
    _dismissKeyboard();
    HapticFeedback.lightImpact();
    controller.submitInput(controller.activeTab.id, input);
  }

  void _stop() {
    controller.cancelLoading(controller.activeTab.id);
  }

  void _openPage(String pageId) {
    _dismissKeyboard();
    HapticFeedback.selectionClick();
    controller.openDestination(
      controller.activeTab.id,
      ArticleDestination(pageId: pageId),
    );
  }

  void _openSearch(String query) {
    _dismissKeyboard();
    HapticFeedback.selectionClick();
    controller.openDestination(
      controller.activeTab.id,
      SearchDestination(query: query),
    );
  }

  void _openPrivateOrRegular() {
    _dismissKeyboard();
    HapticFeedback.lightImpact();
    final isPrivate = !controller.activeTab.isPrivate;
    final created = controller.newTab(isPrivate: isPrivate);
    if (created == null) {
      showAppSnack(context, 'Tab limit reached. Close a tab to open another.');
    }
  }

  void _onPopup(BrowserTab tab) {
    final outcome = controller.triggerPopup(tab.id);
    if (outcome == PopupOutcome.blocked) {
      HapticFeedback.mediumImpact();
      showAppSnack(context, 'Pop-up blocked. Protection is doing its job.');
    } else if (outcome == PopupOutcome.limitReached) {
      showAppSnack(context, 'Tab limit reached. Close a tab to open another.');
    }
  }

  void _onOpenOffer() {
    final opened = controller.openOfferInNewTab(controller.activeTab.id);
    if (!opened) {
      showAppSnack(context, 'Tab limit reached. Close a tab to open another.');
      return;
    }
    HapticFeedback.selectionClick();
  }

  void _back() {
    _dismissKeyboard();
    controller.goBack(controller.activeTab.id);
  }

  void _forward() {
    _dismissKeyboard();
    controller.goForward(controller.activeTab.id);
  }

  void _reloadOrRetry(BrowserTab tab) {
    _dismissKeyboard();
    if (tab.status == TabStatus.error) {
      controller.retry(tab.id);
    } else {
      controller.reload(tab.id);
    }
  }

  void _home() {
    _dismissKeyboard();
    HapticFeedback.selectionClick();
    controller.goToStartPage(controller.activeTab.id);
  }

  void _searchInstead(BrowserTab tab) {
    _dismissKeyboard();
    controller.searchFromError(tab.id);
  }

  @override
  Widget build(BuildContext context) {
    final tab = controller.activeTab;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        const SizedBox(height: 2),
        _AddressBar(
          key: ValueKey('address-${tab.id}'),
          tab: tab,
          onSubmitted: _submit,
          onStop: _stop,
        ),
        if (tab.isPrivate) const _PrivateNotice(),
        _BrowserToolbar(
          tab: tab,
          controller: controller,
          onBack: _back,
          onForward: _forward,
          onReload: () => _reloadOrRetry(tab),
          onHome: _home,
        ),
        if (tab.status == TabStatus.loading)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: tab.progress,
                minHeight: 4,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
                semanticsLabel: 'Page loading progress',
              ),
            ),
          )
        else
          const SizedBox(height: 4),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            reverseDuration: Duration.zero,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _buildBody(tab),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BrowserTab tab) {
    if (tab.status == TabStatus.loading) {
      return _LoadingView(
        key: ValueKey('loading-${tab.id}'),
        tab: tab,
      );
    }
    if (tab.status == TabStatus.error) {
      return _ErrorView(
        key: ValueKey('error-${tab.id}'),
        tab: tab,
        onRetry: () => controller.retry(tab.id),
        onSearch: () => _searchInstead(tab),
        onHome: _home,
      );
    }

    final destination = tab.destination ?? const HomeDestination();
    final Widget content;
    switch (destination) {
      case HomeDestination():
        content = _HomeView(
          tab: tab,
          controller: controller,
          onOpenPrivateOrRegular: _openPrivateOrRegular,
          onOpenPage: _openPage,
          onOpenSearch: _openSearch,
        );
      case SearchDestination(:final query):
        content = _SearchView(
          query: query,
          tab: tab,
          controller: controller,
          onOpenPage: _openPage,
          onOpenSearch: _openSearch,
          onOpenHome: _home,
          onOpenOffer: _onOpenOffer,
        );
      case ArticleDestination(:final pageId):
        final page = PageCatalog.byId(pageId);
        if (page == null) {
          content = _MissingPageView(onHome: _home);
        } else {
          content = _ArticleView(
            page: page,
            tab: tab,
            controller: controller,
            onOpenPage: _openPage,
            onOpenOffer: _onOpenOffer,
            onPopup: () => _onPopup(tab),
          );
        }
    }
    return KeyedSubtree(
      key: ValueKey('ready-${tab.id}-${destination.key}'),
      child: content,
    );
  }
}

class _AddressBar extends StatefulWidget {
  const _AddressBar({
    super.key,
    required this.tab,
    required this.onSubmitted,
    required this.onStop,
  });

  final BrowserTab tab;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onStop;

  @override
  State<_AddressBar> createState() => _AddressBarState();
}

class _AddressBarState extends State<_AddressBar> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.tab.addressText);
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
      return;
    }
    _showAddressStart();
  }

  void _showAddressStart() {
    if (_controller.text.isEmpty) return;
    _controller.value = TextEditingValue(
      text: _controller.text,
      selection: const TextSelection.collapsed(offset: 0),
    );
  }

  @override
  void didUpdateWidget(covariant _AddressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final address = widget.tab.addressText;
    if (!_focusNode.hasFocus && _controller.text != address) {
      _controller.value = TextEditingValue(
        text: address,
        selection: const TextSelection.collapsed(offset: 0),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final input = _controller.text.trim();
    if (input.isEmpty) {
      _focusNode.requestFocus();
      return;
    }
    _focusNode.unfocus();
    widget.onSubmitted(input);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tab = widget.tab;
    final isPrivate = tab.isPrivate;
    final isLoading = tab.status == TabStatus.loading;
    final background =
        isPrivate ? scheme.tertiaryContainer : scheme.surfaceContainerHigh;
    final foreground =
        isPrivate ? scheme.onTertiaryContainer : scheme.onSurface;
    final hintColor =
        isPrivate ? scheme.onTertiaryContainer : scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 6, right: 2),
              child: Icon(
                isPrivate ? Icons.visibility_off_rounded : Icons.search_rounded,
                size: 22,
                color: foreground,
              ),
            ),
            Expanded(
              child: TextField(
                key: const Key('address_field'),
                controller: _controller,
                focusNode: _focusNode,
                style: theme.textTheme.bodyLarge?.copyWith(color: foreground),
                cursorColor: foreground,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,
                textCapitalization: TextCapitalization.none,
                autocorrect: false,
                enableSuggestions: false,
                onSubmitted: (_) => _submit(),
                onTapOutside: (_) => _focusNode.unfocus(),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search or address',
                  hintStyle: theme.textTheme.bodyLarge?.copyWith(
                    color: hintColor,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (isLoading)
              IconButton(
                tooltip: 'Stop loading',
                onPressed: widget.onStop,
                icon: Icon(Icons.close_rounded, color: foreground),
              )
            else
              IconButton.filled(
                tooltip: 'Go',
                onPressed: _submit,
                icon: const Icon(Icons.arrow_forward_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PrivateNotice extends StatelessWidget {
  const _PrivateNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              Icons.visibility_off_rounded,
              size: 18,
              color: scheme.onTertiaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Private tab. History is not saved.',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onTertiaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrowserToolbar extends StatelessWidget {
  const _BrowserToolbar({
    required this.tab,
    required this.controller,
    required this.onBack,
    required this.onForward,
    required this.onReload,
    required this.onHome,
  });

  final BrowserTab tab;
  final FastBrowserController controller;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onReload;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final isReady = tab.status == TabStatus.ready;
    final isLoading = tab.status == TabStatus.loading;
    final isError = tab.status == TabStatus.error;
    final atHome = isReady && tab.destination is HomeDestination;
    final canReload =
        isError || (isReady && tab.destination is! HomeDestination);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: controller.canGoBack(tab) ? onBack : null,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          IconButton(
            tooltip: 'Forward',
            onPressed: controller.canGoForward(tab) ? onForward : null,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
          IconButton(
            tooltip: isError ? 'Try again' : 'Reload',
            onPressed: isLoading || !canReload ? null : onReload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Start page',
            onPressed: atHome ? null : onHome,
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
    );
  }
}

class _PageScroll extends StatelessWidget {
  const _PageScroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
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
                children: children,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({
    required this.tab,
    required this.controller,
    required this.onOpenPrivateOrRegular,
    required this.onOpenPage,
    required this.onOpenSearch,
  });

  final BrowserTab tab;
  final FastBrowserController controller;
  final VoidCallback onOpenPrivateOrRegular;
  final ValueChanged<String> onOpenPage;
  final ValueChanged<String> onOpenSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quickPages = PageCatalog.pagesFor(PageCatalog.quickLinkIds);
    final featured = PageCatalog.pagesFor(PageCatalog.featuredIds);
    final total = controller.totalBlocked;
    final bothOn = controller.blockAds && controller.blockPopups;
    final bothOff = !controller.blockAds && !controller.blockPopups;
    final statusLabel = bothOn
        ? 'Protection is on'
        : bothOff
            ? 'Protection is off'
            : 'Partly protected';
    final summary =
        total == 0 ? 'nothing blocked yet' : '$total kept out this session';

    return _PageScroll(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tab.isPrivate
                    ? 'Private tab. Nothing kept.'
                    : 'Browse fast. Keep the quiet.',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tab.isPrivate
                    ? 'Pages you open here stay out of your history. Close the tab and its trail is gone.'
                    : 'A calmer way to read the web, with ads, trackers and surprise pop-ups kept out of your way.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                ),
                onPressed: onOpenPrivateOrRegular,
                icon: Icon(
                  tab.isPrivate
                      ? Icons.add_rounded
                      : Icons.visibility_off_rounded,
                ),
                label: Text(
                  tab.isPrivate ? 'Open regular tab' : 'Open private tab',
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => showProtectionSheet(context, controller),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        Icon(
                          bothOn ? Icons.shield_rounded : Icons.shield_outlined,
                          size: 20,
                          color: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '$statusLabel · $summary',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: scheme.onPrimaryContainer,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SectionHeading('Quick links'),
        _QuickLinksGrid(pages: quickPages, onOpenPage: onOpenPage),
        const SectionHeading('Worth a read'),
        for (final page in featured)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ArticleCard(
              page: page,
              onTap: () => onOpenPage(page.id),
            ),
          ),
        const SectionHeading('Explore a topic'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final topic in PageCatalog.topics)
              ActionChip(
                label: Text(topic),
                onPressed: () => onOpenSearch(topic),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.offline_bolt_rounded, size: 20, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'FastBrowser includes a hand-picked reading library, so you can explore every feature without a connection.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickLinksGrid extends StatelessWidget {
  const _QuickLinksGrid({required this.pages, required this.onOpenPage});

  final List<WebPage> pages;
  final ValueChanged<String> onOpenPage;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 620 ? 4 : 2;
        final rows = <Widget>[];
        for (var start = 0; start < pages.length; start += columns) {
          final cells = <Widget>[];
          for (var index = start; index < start + columns; index++) {
            if (index > start) cells.add(const SizedBox(width: 12));
            cells.add(
              Expanded(
                child: index < pages.length
                    ? _QuickLinkCard(
                        page: pages[index],
                        onTap: () => onOpenPage(pages[index].id),
                      )
                    : const SizedBox.shrink(),
              ),
            );
          }
          rows.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: cells,
                ),
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _QuickLinkCard extends StatelessWidget {
  const _QuickLinkCard({required this.page, required this.onTap});

  final WebPage page;
  final VoidCallback onTap;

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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiBadge(
                emoji: page.emoji,
                size: 42,
                background: tone.background,
              ),
              const SizedBox(height: 10),
              Text(
                page.siteName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                page.quickTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.page, required this.onTap});

  final WebPage page;
  final VoidCallback onTap;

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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiBadge(
                emoji: page.emoji,
                size: 52,
                background: tone.background,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          page.siteName,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '·',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          page.category,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        Text(
                          '${page.readMinutes} min read',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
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
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({super.key, required this.tab});

  final BrowserTab tab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = tab.title.startsWith('Search: ')
        ? 'Searching for “${tab.title.substring(8)}”'
        : 'Opening ${tab.title}';

    return Semantics(
      liveRegion: true,
      label: 'Loading page',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.language_rounded,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SkeletonBox(
                      height: 188,
                      radius: 24,
                      color: scheme.surfaceContainerHigh,
                    ),
                    const SizedBox(height: 16),
                    const _SkeletonBox(height: 18, width: 120),
                    const SizedBox(height: 12),
                    const _SkeletonBox(height: 30),
                    const SizedBox(height: 8),
                    const _SkeletonBox(height: 30, width: 250),
                    const SizedBox(height: 20),
                    const _SkeletonBox(height: 14),
                    const SizedBox(height: 8),
                    const _SkeletonBox(height: 14),
                    const SizedBox(height: 8),
                    const _SkeletonBox(height: 14, width: 220),
                    const SizedBox(height: 20),
                    const Row(
                      children: [
                        Expanded(child: _SkeletonBox(height: 112, radius: 20)),
                        SizedBox(width: 12),
                        Expanded(child: _SkeletonBox(height: 112, radius: 20)),
                      ],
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

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.height,
    this.width,
    this.radius = 10,
    this.color,
  });

  final double height;
  final double? width;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    super.key,
    required this.tab,
    required this.onRetry,
    required this.onSearch,
    required this.onHome,
  });

  final BrowserTab tab;
  final VoidCallback onRetry;
  final VoidCallback onSearch;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight =
            constraints.maxHeight > 56 ? constraints.maxHeight - 56 : 0.0;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.explore_off_rounded,
                        size: 44,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "We couldn't open that page",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "This address isn't part of the reading library included with this edition of FastBrowser. Try again, search the library, or head back to your start page.",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: onSearch,
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Search instead'),
                    ),
                    const SizedBox(height: 4),
                    TextButton.icon(
                      onPressed: onHome,
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('Go to start page'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MissingPageView extends StatelessWidget {
  const _MissingPageView({required this.onHome});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.menu_book_outlined,
      title: 'This page has moved',
      message:
          'The page you were looking for is no longer part of the reading library.',
      actionLabel: 'Go to start page',
      actionIcon: Icons.home_outlined,
      onAction: onHome,
    );
  }
}

class _ArticleView extends StatelessWidget {
  const _ArticleView({
    required this.page,
    required this.tab,
    required this.controller,
    required this.onOpenPage,
    required this.onOpenOffer,
    required this.onPopup,
  });

  final WebPage page;
  final BrowserTab tab;
  final FastBrowserController controller;
  final ValueChanged<String> onOpenPage;
  final VoidCallback onOpenOffer;
  final VoidCallback onPopup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = toneColors(scheme, page.tone);
    final saved = controller.isBookmarked(page.id);
    final adsAllowed = !controller.blockAds;
    final related = PageCatalog.pagesFor(page.relatedIds);

    return _PageScroll(
      children: [
        if (tab.blockedOnTab > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShieldStrip(
              count: tab.blockedOnTab,
              onTap: () => showProtectionSheet(context, controller),
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: tone.background,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EmojiBadge(
                    emoji: page.emoji,
                    size: 56,
                    background: scheme.surface,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _LabelChip(
                          icon: page.isPromotion
                              ? Icons.campaign_rounded
                              : Icons.sell_outlined,
                          label: page.isPromotion ? 'Sponsored' : page.category,
                          background: scheme.surface,
                          foreground: scheme.onSurface,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                page.siteName,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: tone.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                page.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: tone.foreground,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                page.summary,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: tone.foreground,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _MetaItem(
              icon: Icons.schedule_rounded,
              label: '${page.readMinutes} min read',
            ),
            _MetaItem(
              icon: Icons.calendar_today_rounded,
              label: page.publishedLabel,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => toggleSaved(context, controller, page.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: saved ? scheme.primary : scheme.onSurface,
              side: BorderSide(
                color: saved ? scheme.primary : scheme.outline,
              ),
            ),
            icon: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
            label: Text(saved ? 'Saved' : 'Save page'),
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < page.blocks.length; i++) ...[
          _buildBlock(context, page.blocks[i]),
          if (adsAllowed && i == 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _SponsoredCard(onTap: onOpenOffer),
            ),
        ],
        if (adsAllowed && page.blocks.length <= 1)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            child: _SponsoredCard(onTap: onOpenOffer),
          ),
        if (related.isNotEmpty) ...[
          const SectionHeading('More to explore', top: 12),
          for (final item in related)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ArticleCard(
                page: item,
                onTap: () => onOpenPage(item.id),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildBlock(BuildContext context, ContentBlock block) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return switch (block) {
      ParagraphBlock(:final text) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ),
      HeadingBlock(:final text) => Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10),
          child: Text(
            text,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ),
      BulletsBlock(:final items) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      CalloutBlock(:final emoji, :final title, :final text) => Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (emoji != null) ...[
                ExcludeSemantics(
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 24, height: 1.2),
                  ),
                ),
                const SizedBox(width: 12),
              ] else ...[
                Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 22,
                  color: scheme.primary,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      QuoteBlock(:final text, :final attribution) => Container(
          margin: const EdgeInsets.only(top: 4, bottom: 16),
          padding: const EdgeInsets.only(left: 16),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: scheme.primary, width: 4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '“$text”',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                attribution,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      PopupDemoBlock(:final label) => Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Try the pop-up test',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'This link tries to open a partner page in a new tab.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onPopup,
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(label),
              ),
            ],
          ),
        ),
    };
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ShieldStrip extends StatelessWidget {
  const _ShieldStrip({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.shield_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$count blocked in this tab',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SponsoredCard extends StatelessWidget {
  const _SponsoredCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  'Sponsored',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Meadow & Co.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'A slower morning starts here',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Stoneware, linen and small weekend puzzles for an unhurried start to the day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.arrow_outward_rounded),
            label: const Text('View offer'),
          ),
        ],
      ),
    );
  }
}

class _SearchView extends StatelessWidget {
  const _SearchView({
    required this.query,
    required this.tab,
    required this.controller,
    required this.onOpenPage,
    required this.onOpenSearch,
    required this.onOpenHome,
    required this.onOpenOffer,
  });

  final String query;
  final BrowserTab tab;
  final FastBrowserController controller;
  final ValueChanged<String> onOpenPage;
  final ValueChanged<String> onOpenSearch;
  final VoidCallback onOpenHome;
  final VoidCallback onOpenOffer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final results = PageCatalog.search(query);
    final adsAllowed = !controller.blockAds;

    return _PageScroll(
      children: [
        if (tab.blockedOnTab > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShieldStrip(
              count: tab.blockedOnTab,
              onTap: () => showProtectionSheet(context, controller),
            ),
          ),
        Text(
          'Search',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          results.isEmpty ? 'No matches for “$query”' : 'Results for “$query”',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          results.isEmpty
              ? 'Try a different word, or start again from a topic.'
              : '${results.length} ${results.length == 1 ? 'page' : 'pages'} in your library',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (results.isEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.search_off_rounded,
                    size: 34,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nothing matched that search',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try a shorter phrase, check the spelling, or pick one of the topics below.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onOpenHome,
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Go to start page'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Popular topics',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final topic in PageCatalog.topics)
                ActionChip(
                  label: Text(topic),
                  onPressed: () => onOpenSearch(topic),
                ),
            ],
          ),
        ] else ...[
          if (adsAllowed)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _SponsoredCard(onTap: onOpenOffer),
            ),
          for (final page in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SearchResultCard(
                page: page,
                onTap: () => onOpenPage(page.id),
              ),
            ),
        ],
      ],
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.page, required this.onTap});

  final WebPage page;
  final VoidCallback onTap;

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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EmojiBadge(
                    emoji: page.emoji,
                    size: 42,
                    background: tone.background,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${page.siteName} · ${page.category}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                page.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                page.summary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${page.readMinutes} min read',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
