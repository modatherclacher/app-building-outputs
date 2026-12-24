import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/shelf_dialog.dart';
import 'audio_player_screen.dart';
import 'book_details_screen.dart';

String _bookCountLabel(int count) {
  if (count == 0) return 'لا كتاب';
  if (count == 1) return 'كتاب واحد';
  if (count == 2) return 'كتابان';
  if (count >= 3 && count <= 10) return 'كتب';
  return 'كتابًا';
}

String _completedHeadline(int count) {
  if (count == 1) return 'أنجزت كتابًا واحدًا 🎉';
  if (count == 2) return 'أنجزت كتابين 🎉';
  if (count >= 3 && count <= 10) return 'أنجزت ${arNum(count)} كتب 🎉';
  return 'أنجزت ${arNum(count)} كتابًا 🎉';
}

class ShelvesScreen extends StatelessWidget {
  const ShelvesScreen({
    super.key,
    required this.state,
    required this.onOpenLibrary,
  });

  final AppState state;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('رفوفي'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'المفضلة'),
              Tab(text: 'رفوفي'),
              Tab(text: 'المكتملة'),
              Tab(text: 'التحميلات'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: AnimatedBuilder(
              animation: state,
              builder: (context, _) {
                return TabBarView(
                  children: [
                    _FavoritesTab(state: state, onOpenLibrary: onOpenLibrary),
                    _ShelvesTab(state: state),
                    _CompletedTab(state: state, onOpenLibrary: onOpenLibrary),
                    _DownloadsTab(state: state, onOpenLibrary: onOpenLibrary),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab({required this.state, required this.onOpenLibrary});

  final AppState state;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final books = state.favoriteBooks;
    if (books.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'لا توجد كتب في المفضلة',
        message:
            'اضغط على القلب في صفحة أي كتاب لإضافته إلى المفضلة والرجوع إليه سريعًا.',
        actionLabel: 'استكشف المكتبة',
        actionIcon: Icons.explore_rounded,
        onAction: onOpenLibrary,
      );
    }
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
          child: Row(
            children: [
              Icon(Icons.favorite_rounded, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${arNum(books.length)} ${_bookCountLabel(books.length)} في المفضلة',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        BooksGrid(
          books: books,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onTap: (book) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BookDetailsScreen(state: state, bookId: book.id),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ShelvesTab extends StatelessWidget {
  const _ShelvesTab({required this.state});

  final AppState state;

  Future<void> _createShelf(BuildContext context) async {
    await showCreateShelfDialog(context, state);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelves = state.shelves;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        SurfaceBox(
          color: scheme.surfaceContainerLow,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.collections_bookmark_rounded, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'نظّم قراءاتك في رفوف خاصة بك؛ رفّ للقراءات القادمة، ورفّ للشعر، ورفّ للسفر... أنشئ ما تشاء من الرفوف.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              _createShelf(context);
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('إنشاء رف جديد'),
          ),
        ),
        const SizedBox(height: 18),
        if (shelves.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 26),
            child: Column(
              children: [
                Icon(
                  Icons.collections_bookmark_outlined,
                  size: 52,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text('لا توجد رفوف بعد', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'اضغط على «إنشاء رف جديد» لتبدأ تنظيم مكتبتك كما تحب.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          for (final shelf in shelves)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ShelfCard(state: state, shelf: shelf),
            ),
      ],
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({required this.state, required this.shelf});

  final AppState state;
  final Shelf shelf;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = paletteFor(shelf.paletteIndex);
    final books = state.booksForShelf(shelf.id);
    final countText = books.isEmpty
        ? 'لا كتب بعد — أضف كتبًا من صفحة الكتاب'
        : '${arNum(books.length)} ${_bookCountLabel(books.length)} • ${books.take(2).map((b) => b.title).join('، ')}';

    return SurfaceBox(
      radius: 20,
      padding: const EdgeInsets.all(12),
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ShelfDetailScreen(state: state, shelfId: shelf.id),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [palette.end, palette.start],
              ),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: Text(shelf.emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  shelf.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  countText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_left_rounded, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

class _CompletedTab extends StatelessWidget {
  const _CompletedTab({required this.state, required this.onOpenLibrary});

  final AppState state;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = state.completedBooks;
    if (books.isEmpty) {
      return EmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'لم تُكمل أي كتاب بعد',
        message:
            'عندما تصل إلى نهاية الكتاب أو تُكمل الاستماع إليه، سيظهر هنا مع احتفاء خاص بك 🎉',
        actionLabel: 'استكشف المكتبة',
        actionIcon: Icons.explore_rounded,
        onAction: onOpenLibrary,
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
          child: SurfaceBox(
            radius: 22,
            padding: const EdgeInsets.all(16),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color.alphaBlend(
                  AppTheme.gold.withValues(alpha: 0.22),
                  scheme.surfaceContainer,
                ),
                scheme.surfaceContainer,
              ],
            ),
            child: Row(
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: const Text('🏆', style: TextStyle(fontSize: 32)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _completedHeadline(books.length),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'كتب أتممتها قراءةً أو استماعًا. اضغط على أي كتاب لإعادة القراءة أو الاستماع.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        BooksGrid(
          books: books,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onTap: (book) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BookDetailsScreen(state: state, bookId: book.id),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DownloadsTab extends StatelessWidget {
  const _DownloadsTab({required this.state, required this.onOpenLibrary});

  final AppState state;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = state.downloadedBooks;
    final tracks = state.downloadedAudioTracks;
    if (books.isEmpty && tracks.isEmpty) {
      return EmptyState(
        icon: Icons.download_for_offline_outlined,
        title: 'لا توجد تحميلات بعد',
        message:
            'احفظ الكتب والملفات الصوتية لتجدها هنا وتعود إليها في أي وقت دون اتصال بالإنترنت.',
        actionLabel: 'استكشف المكتبة',
        actionIcon: Icons.explore_rounded,
        onAction: onOpenLibrary,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Text(
          'المحتوى المحفوظ متاح لك داخل التطبيق للقراءة والاستماع دون إنترنت.',
          style: theme.textTheme.bodySmall,
        ),
        if (books.isNotEmpty) ...[
          _GroupLabel(
            icon: Icons.menu_book_rounded,
            label: 'كتب للقراءة (${arNum(books.length)})',
          ),
          for (final book in books)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BookRowTile(
                book: book,
                subtitle: 'محفوظ للقراءة دون إنترنت',
                progress: state.progressFor(book.id) > 0.005
                    ? state.progressFor(book.id)
                    : null,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          BookDetailsScreen(state: state, bookId: book.id),
                    ),
                  );
                },
                trailing: IconButton(
                  tooltip: 'إزالة من التحميلات',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    state.toggleBookDownload(book.id);
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ),
            ),
        ],
        if (tracks.isNotEmpty) ...[
          _GroupLabel(
            icon: Icons.headphones_rounded,
            label: 'استماع دون إنترنت (${arNum(tracks.length)})',
          ),
          for (final track in tracks)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AudioTrackTile(
                track: track,
                fraction: state.audioFraction(track),
                isFinished: state.isAudioFinished(track),
                isCurrent: state.currentTrack?.id == track.id,
                isPlaying: state.isPlaying,
                subtitle: 'محفوظ للاستماع دون إنترنت',
                onTap: () {
                  state.openAudioTrack(track);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AudioPlayerScreen(state: state),
                    ),
                  );
                },
                trailing: IconButton(
                  tooltip: 'إزالة من التحميلات',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    state.toggleAudioDownload(track.id);
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ),
            ),
        ],
        const SizedBox(height: 4),
        Text(
          'ملاحظة: التشغيل الصوتي تجريبي في هذه النسخة، والكتب المحفوظة تظهر هنا للوصول السريع.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ShelfDetailScreen extends StatelessWidget {
  const ShelfDetailScreen({
    super.key,
    required this.state,
    required this.shelfId,
  });

  final AppState state;
  final String shelfId;

  Future<void> _confirmDelete(BuildContext context, Shelf shelf) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الرف؟'),
        content: Text(
          'سيُحذف رف «${shelf.name}» من مكتبتك. الكتب نفسها لن تُحذف، ويمكنك إضافتها إلى رفوف أخرى.',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف الرف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    state.deleteShelf(shelf.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final shelf = state.shelfById(shelfId);
        if (shelf == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('الرف')),
            body: EmptyState(
              icon: Icons.bookmark_remove_outlined,
              title: 'هذا الرف لم يعد موجودًا',
              message: 'ربما حُذف الرف. يمكنك إنشاء رف جديد من صفحة «رفوفي».',
              actionLabel: 'رجوع',
              actionIcon: Icons.arrow_back_rounded,
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }
        final books = state.booksForShelf(shelf.id);
        return Scaffold(
          appBar: AppBar(
            title: Text('${shelf.emoji} ${shelf.name}'),
            actions: [
              IconButton(
                tooltip: 'حذف الرف',
                onPressed: () => _confirmDelete(context, shelf),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: books.isEmpty
                  ? EmptyState(
                      icon: Icons.collections_bookmark_outlined,
                      title: 'هذا الرف فارغ',
                      message:
                          'أضف كتبًا إلى هذا الرف من صفحة أي كتاب عبر زر «إضافة إلى رف»، لتجدها مجتمعة هنا.',
                      actionLabel: 'العودة إلى رفوفي',
                      actionIcon: Icons.arrow_back_rounded,
                      onAction: () => Navigator.of(context).pop(),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${arNum(books.length)} ${_bookCountLabel(books.length)} في هذا الرف',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              Text(
                                'اضغط × للإزالة',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: BooksGrid(
                            books: books,
                            removeTooltip: 'إزالة من الرف',
                            onRemove: (book) {
                              HapticFeedback.selectionClick();
                              state.removeFromShelf(shelf.id, book.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'أُزيل «${book.title}» من رف «${shelf.name}»',
                                    ),
                                  ),
                                );
                            },
                            onTap: (book) {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BookDetailsScreen(
                                    state: state,
                                    bookId: book.id,
                                  ),
                                ),
                              );
                            },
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
}
