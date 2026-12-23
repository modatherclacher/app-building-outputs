import 'package:flutter/material.dart';

import '../models/note.dart';
import '../state/notes_controller.dart';
import '../utils/formatters.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key, required this.controller});

  final NotesController controller;

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch({bool unfocus = true}) {
    _searchController.clear();
    if (unfocus) _searchFocus.unfocus();
    setState(() => _query = '');
  }

  void _handleSave(Note note) {
    widget.controller.save(note);
    if (_query.isNotEmpty && mounted) {
      _searchController.clear();
      setState(() => _query = '');
    }
  }

  Future<void> _openEditor([Note? note]) async {
    _searchFocus.unfocus();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 260),
        reverseTransitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        pageBuilder: (context, animation, secondaryAnimation) {
          return NoteEditorScreen(
            note: note,
            onSave: _handleSave,
            onDelete: note == null ? null : widget.controller.delete,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(opacity: curved, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final hasQuery = _query.trim().isNotEmpty;
        final notes = widget.controller.search(_query);
        final total = widget.controller.count;
        final showSearch = total > 0 || hasQuery;
        final showFab = hasQuery || notes.isNotEmpty;
        final subtitle = hasQuery
            ? resultCountLabel(notes.length)
            : total == 0
            ? 'مساحتك للكتابة'
            : noteCountLabel(total);

        return Scaffold(
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: _openEditor,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('ملاحظة جديدة'),
                )
              : null,
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ملاحظات', style: theme.textTheme.headlineLarge),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (showSearch)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    sliver: SliverToBoxAdapter(child: _buildSearchField(theme)),
                  ),
                if (notes.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      hasQuery: hasQuery,
                      bottomInset: hasQuery ? 104 : 24,
                      onPrimaryAction: hasQuery
                          ? () => _clearSearch()
                          : () => _openEditor(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                    sliver: SliverList.builder(
                      itemCount: notes.length,
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == notes.length - 1 ? 0 : 12,
                          ),
                          child: NoteCard(
                            note: note,
                            onTap: () => _openEditor(note),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchField(ThemeData theme) {
    final scheme = theme.colorScheme;
    return TextField(
      controller: _searchController,
      focusNode: _searchFocus,
      onChanged: _onQueryChanged,
      onTapOutside: (_) => _searchFocus.unfocus(),
      textInputAction: TextInputAction.search,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: scheme.onSurface,
        height: 1.4,
      ),
      decoration: InputDecoration(
        hintText: 'ابحث في ملاحظاتك',
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 22,
          color: scheme.onSurfaceVariant,
        ),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'مسح البحث',
                onPressed: _clearSearch,
                icon: const Icon(Icons.close_rounded, size: 20),
                color: scheme.onSurfaceVariant,
              ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasQuery,
    required this.onPrimaryAction,
    required this.bottomInset,
  });

  final bool hasQuery;
  final VoidCallback onPrimaryAction;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 28, 24, bottomInset),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasQuery ? Icons.search_off_rounded : Icons.edit_note_rounded,
                size: 44,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 20),
              Text(
                hasQuery ? 'لا توجد نتائج' : 'لا توجد ملاحظات بعد',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 8),
              Text(
                hasQuery
                    ? 'جرّب كلمة أخرى، أو امسح البحث لعرض كل ملاحظاتك.'
                    : 'دوّن فكرة أو مهمة، وستظهر هنا.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (hasQuery)
                TextButton.icon(
                  onPressed: onPrimaryAction,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('مسح البحث'),
                )
              else
                FilledButton.icon(
                  onPressed: onPrimaryAction,
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text('اكتب أول ملاحظة'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
