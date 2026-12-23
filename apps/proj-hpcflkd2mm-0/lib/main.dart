import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controller.dart';
import 'models.dart';
import 'screens/browser_screen.dart';
import 'screens/history_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/settings_screen.dart';
import 'sheets.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  runApp(const FastBrowserApp());
}

class FastBrowserApp extends StatefulWidget {
  const FastBrowserApp({super.key});

  @override
  State<FastBrowserApp> createState() => _FastBrowserAppState();
}

class _FastBrowserAppState extends State<FastBrowserApp> {
  late final FastBrowserController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FastBrowserController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'FastBrowser',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.themeMode,
          home: AppShell(controller: _controller),
        );
      },
    );
  }
}

enum _BrowseMenuAction {
  newTab,
  newPrivateTab,
  toggleSave,
  protection,
  startPage,
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final FastBrowserController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  FastBrowserController get _controller => widget.controller;

  void _selectSection(int index) {
    if (_index == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _openFromLibrary(String pageId) {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    final tab = _controller.activeTab;
    _controller.openDestination(tab.id, ArticleDestination(pageId: pageId));
    if (_index != 0) {
      setState(() => _index = 0);
    }
  }

  void _handleBrowseMenu(_BrowseMenuAction action) {
    final tab = _controller.activeTab;
    switch (action) {
      case _BrowseMenuAction.newTab:
        HapticFeedback.lightImpact();
        if (_controller.newTab() == null) {
          showAppSnack(
            context,
            'Tab limit reached. Close a tab to open another.',
          );
        }
      case _BrowseMenuAction.newPrivateTab:
        HapticFeedback.lightImpact();
        if (_controller.newTab(isPrivate: true) == null) {
          showAppSnack(
            context,
            'Tab limit reached. Close a tab to open another.',
          );
        }
      case _BrowseMenuAction.toggleSave:
        final destination = tab.destination;
        if (tab.status == TabStatus.ready &&
            destination is ArticleDestination) {
          toggleSaved(context, _controller, destination.pageId);
        }
      case _BrowseMenuAction.protection:
        showProtectionSheet(context, _controller);
      case _BrowseMenuAction.startPage:
        HapticFeedback.selectionClick();
        _controller.goToStartPage(tab.id);
    }
  }

  Future<void> _confirmClearHistory() async {
    if (_controller.history.isEmpty) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Clear history?',
      message:
          'This removes every page from your history. It cannot be undone.',
      confirmLabel: 'Clear history',
      destructive: true,
    );
    if (!ok || !mounted) return;
    _controller.clearHistory();
    showAppSnack(context, 'History cleared');
  }

  PopupMenuItem<_BrowseMenuAction> _menuItem(
    _BrowseMenuAction action,
    IconData icon,
    String label,
  ) {
    return PopupMenuItem<_BrowseMenuAction>(
      value: action,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    switch (_index) {
      case 0:
        final scheme = Theme.of(context).colorScheme;
        final tab = _controller.activeTab;
        final destination = tab.destination;
        final pageId =
            tab.status == TabStatus.ready && destination is ArticleDestination
                ? destination.pageId
                : null;
        final isSaved = pageId != null && _controller.isBookmarked(pageId);

        return AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'FastBrowser',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: 'Tabs',
              onPressed: () => showTabsSheet(context, _controller),
              icon: Badge.count(
                count: _controller.tabs.length,
                backgroundColor:
                    tab.isPrivate ? scheme.tertiary : scheme.primary,
                textColor: tab.isPrivate ? scheme.onTertiary : scheme.onPrimary,
                child: const Icon(Icons.tab_rounded),
              ),
            ),
            PopupMenuButton<_BrowseMenuAction>(
              tooltip: 'More options',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: _handleBrowseMenu,
              itemBuilder: (context) => [
                _menuItem(
                  _BrowseMenuAction.newTab,
                  Icons.add_rounded,
                  'New tab',
                ),
                _menuItem(
                  _BrowseMenuAction.newPrivateTab,
                  Icons.visibility_off_outlined,
                  'New private tab',
                ),
                if (pageId != null)
                  _menuItem(
                    _BrowseMenuAction.toggleSave,
                    isSaved
                        ? Icons.bookmark_remove_outlined
                        : Icons.bookmark_add_outlined,
                    isSaved ? 'Remove from saved' : 'Save page',
                  ),
                _menuItem(
                  _BrowseMenuAction.protection,
                  Icons.shield_outlined,
                  'Protection report',
                ),
                _menuItem(
                  _BrowseMenuAction.startPage,
                  Icons.home_outlined,
                  'Go to start page',
                ),
              ],
            ),
          ],
        );
      case 1:
        return AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Saved'),
        );
      case 2:
        return AppBar(
          automaticallyImplyLeading: false,
          title: const Text('History'),
          actions: [
            if (_controller.history.isNotEmpty)
              IconButton(
                tooltip: 'Clear history',
                onPressed: _confirmClearHistory,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
          ],
        );
      default:
        return AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Settings'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: IndexedStack(
        index: _index,
        children: [
          BrowserScreen(controller: _controller),
          SavedScreen(
            controller: _controller,
            onBrowse: () => _selectSection(0),
            onOpenPage: _openFromLibrary,
          ),
          HistoryScreen(
            controller: _controller,
            onBrowse: () => _selectSection(0),
            onOpenPage: _openFromLibrary,
          ),
          SettingsScreen(
            controller: _controller,
            onBrowse: () => _selectSection(0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectSection,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Browse',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
