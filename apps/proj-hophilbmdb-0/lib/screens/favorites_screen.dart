import 'package:flutter/material.dart';

import '../state.dart';
import '../widgets/favorite_button.dart';
import '../widgets/photo_image.dart';
import 'viewer_screen.dart';

/// شاشة المفضلة: الصور المضافة مع دعم المشاهدة دون إنترنت
/// للصور التي تم تخزينها مسبقًا.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _openViewer(BuildContext context, Photo photo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ViewerScreen(photo: photo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final favorites = state.favoriteSeeds.toList(growable: false);

    if (favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            const Text('لا توجد صور مفضلة بعد'),
            const SizedBox(height: 4),
            Text(
              'اضغط على القلب في أي صورة لإضافتها هنا',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: favorites.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final seed = favorites[index];
        final photo = Photo(seed: seed);
        final cached = state.offlineCache[seed];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 64,
                height: 64,
                child: cached != null
                    ? Image.memory(cached, fit: BoxFit.cover)
                    : PhotoImage(url: photo.thumbUrl),
              ),
            ),
            title: Text('صورة $seed'),
            subtitle: Text(
              cached != null ? 'محفوظة للمشاهدة دون إنترنت' : 'تحتاج اتصالًا للعرض',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FavoriteButton(seed: seed),
                IconButton(
                  tooltip: 'عرض',
                  onPressed: () => _openViewer(context, photo),
                  icon: const Icon(Icons.chevron_left),
                ),
              ],
            ),
            onTap: () => _openViewer(context, photo),
          ),
        );
      },
    );
  }
}
