import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../state/scopes.dart';
import '../widgets/common.dart';
import '../widgets/reader_settings_sheet.dart';
import 'book_details_screen.dart';
import 'browse_screen.dart';
import 'downloads_screen.dart';
import 'import_sheet.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _openImport(BuildContext context) async {
    final book = await showImportSheet(context);
    if (book == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('تمت إضافة «${book.title}» إلى مكتبتك.')),
      );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _showAbout(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: LinearGradient(
                    colors: [colors.primary, const Color(0xFFB87B2A)],
                  ),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  color: colors.onPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'مكتبة الأدب العربي',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'مكتبتك الرقمية للقراءة والاستماع، بتصميم عربي أنيق وتجربة هادئة ترافقك في كل صفحة.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                const _AboutRow(
                  icon: Icons.auto_stories_rounded,
                  title: '٢٧ عملًا مختارًا',
                  subtitle:
                      'روايات وقصص وشعر وفلسفة وتاريخ وعلم نفس واقتصاد، إضافة إلى كتب صوتية وبودكاست.',
                ),
                const _AboutRow(
                  icon: Icons.chrome_reader_mode_rounded,
                  title: 'قارئ عربي متقن',
                  subtitle:
                      'نص متصل، وتحكم كامل في حجم الخط ونوعه ولون الخلفية، وحفظ تلقائي لموضع القراءة.',
                ),
                const _AboutRow(
                  icon: Icons.headphones_rounded,
                  title: 'استماع دون اتصال',
                  subtitle:
                      'مشغّل مدمج للكتب الصوتية والبودكاست مع سرعات متعددة وتقديم وتأخير.',
                ),
                const _AboutRow(
                  icon: Icons.folder_open_rounded,
                  title: 'مكتبتك الخاصة',
                  subtitle:
                      'استورد ملفات PDF و EPUB و TXT، ونظّم كتبك في رفوف، وتابع إنجازاتك.',
                ),
                const SizedBox(height: 8),
                Text(
                  'الإصدار ١٫٠ • صُنعت بحب للقارئ العربي',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = controller.readerSettings;
    final isDark = controller.themeMode == ThemeMode.dark;
    final readingMinutes = controller.readingMinutesTotal;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            titleSpacing: 20,
            backgroundColor: theme.scaffoldBackgroundColor,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'حسابي',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'مكتبتك وإعدادات القراءة',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _ProfileHeader(
                    booksCount: controller.books.length,
                    completedCount: controller.completedBooks.length,
                    readingMinutes: readingMinutes,
                  ),
                ),
                const SizedBox(height: 26),
                const SectionHeader(title: 'مكتبتي'),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SettingsGroup(
                    children: [
                      _ProfileTile(
                        icon: Icons.favorite_rounded,
                        iconColor: colors.tertiary,
                        iconBackground:
                            colors.tertiaryContainer.withValues(alpha: 0.55),
                        title: 'المفضلة',
                        subtitle: 'الكتب التي أحببتها',
                        countLabel: arDigits(
                          controller.favoriteBooks.length,
                        ),
                        onTap: () => _push(
                          context,
                          const BrowseScreen(favoritesOnly: true),
                        ),
                      ),
                      _ProfileTile(
                        icon: Icons.download_done_rounded,
                        iconColor: colors.secondary,
                        iconBackground:
                            colors.secondaryContainer.withValues(alpha: 0.55),
                        title: 'الكتب المحمّلة',
                        subtitle: 'متاحة لك دون اتصال',
                        countLabel: arDigits(
                          controller.downloadedBooks.length,
                        ),
                        onTap: () => _push(
                          context,
                          const DownloadsScreen(),
                        ),
                      ),
                      _ProfileTile(
                        icon: Icons.task_alt_rounded,
                        iconColor: colors.primary,
                        title: 'كتب أنهيتها',
                        subtitle: 'إنجازاتك القرائية',
                        countLabel: arDigits(
                          controller.completedBooks.length,
                        ),
                        onTap: () => _push(
                          context,
                          const BrowseScreen(completedOnly: true),
                        ),
                      ),
                      _ProfileTile(
                        icon: Icons.library_add_rounded,
                        iconColor: colors.onSurface,
                        iconBackground: colors.surfaceContainerHighest,
                        title: 'أضف كتابًا من ملف',
                        subtitle: 'استورد PDF أو EPUB أو TXT',
                        onTap: () => _openImport(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const SectionHeader(title: 'المظهر'),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SettingsGroup(
                    children: [
                      _ProfileTile(
                        icon: isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        iconColor: isDark
                            ? colors.primary
                            : const Color(0xFF8A5A0A),
                        iconBackground: isDark
                            ? colors.primaryContainer.withValues(alpha: 0.65)
                            : const Color(0xFFFFE4B0),
                        title: 'الوضع الليلي',
                        subtitle: isDark
                            ? 'خلفية سوداء فاخرة بلمسات ذهبية'
                            : 'خلفية فاتحة دافئة مريحة للقراءة',
                        trailing: Switch(
                          value: isDark,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            controller.setThemeMode(
                              value ? ThemeMode.dark : ThemeMode.light,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const SectionHeader(title: 'القراءة'),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SettingsGroup(
                    children: [
                      _ProfileTile(
                        icon: Icons.format_size_rounded,
                        title: 'إعدادات القارئ',
                        subtitle:
                            'حجم ${arDigits(settings.fontSize.round())} • خط ${settings.font.label} • ${settings.theme.label}',
                        onTap: () {
                          HapticFeedback.selectionClick();
                          showReaderSettingsSheet(context);
                        },
                      ),
                      _ProfileTile(
                        icon: Icons.restart_alt_rounded,
                        iconColor: colors.onSurfaceVariant,
                        iconBackground: colors.surfaceContainerHighest,
                        title: 'إعادة ضبط إعدادات القراءة',
                        subtitle: 'العودة إلى الإعدادات الافتراضية',
                        onTap: () {
                          HapticFeedback.selectionClick();
                          controller.resetReaderSettings();
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'تمت إعادة ضبط إعدادات القراءة.',
                                ),
                              ),
                            );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const SectionHeader(title: 'حول'),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SettingsGroup(
                    children: [
                      _ProfileTile(
                        icon: Icons.info_outline_rounded,
                        title: 'عن المكتبة',
                        subtitle: 'مكتبة الأدب العربي • الإصدار ١٫٠',
                        onTap: () => _showAbout(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'صُنعت هذه المكتبة بحب للقارئ العربي',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.booksCount,
    required this.completedCount,
    required this.readingMinutes,
  });

  final int booksCount;
  final int completedCount;
  final int readingMinutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            colors.primaryContainer.withValues(alpha: 0.55),
            colors.surfaceContainer,
          ],
        ),
        border: Border.all(color: colors.primary.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, const Color(0xFFB87B2A)],
                  ),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: colors.onPrimary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'قارئ المكتبة',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'رفيقك اليومي للقراءة والاستماع',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Stat(
                    value: arDigits(booksCount),
                    label: 'في المكتبة',
                  ),
                ),
                Container(
                  width: 1,
                  height: 34,
                  color: colors.outlineVariant,
                ),
                Expanded(
                  child: _Stat(
                    value: arDigits(completedCount),
                    label: 'أكملتها',
                  ),
                ),
                Container(
                  width: 1,
                  height: 34,
                  color: colors.outlineVariant,
                ),
                Expanded(
                  child: _Stat(
                    value: compactNumber(readingMinutes),
                    label: 'دقيقة قراءة',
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 21,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 66,
                  color: colors.outlineVariant.withValues(alpha: 0.7),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.countLabel,
    this.iconColor,
    this.iconBackground,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? countLabel;
  final Color? iconColor;
  final Color? iconBackground;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = iconColor ?? colors.primary;
    final background =
        iconBackground ?? colors.primaryContainer.withValues(alpha: 0.55);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 21, color: foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (countLabel != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  countLabel!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: 6),
              trailing!,
            ],
            if (onTap != null)
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 22,
                  color: colors.onSurfaceVariant.withValues(alpha: 0.8),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: colors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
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
