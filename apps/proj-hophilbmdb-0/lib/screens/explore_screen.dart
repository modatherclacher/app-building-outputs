import 'dart:math';

import 'package:flutter/material.dart';

import '../state.dart';
import '../widgets/favorite_button.dart';
import '../widgets/photo_image.dart';
import 'viewer_screen.dart';

/// شاشة الاستكشاف: صورة عشوائية جديدة عند كل نقرة.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final Random _random = Random();
  late Photo _current;

  @override
  void initState() {
    super.initState();
    _current = _nextPhoto();
  }

  Photo _nextPhoto() {
    return Photo(
      seed: 'x${_random.nextInt(100000)}',
      width: 640,
      height: 640,
    );
  }

  void _shuffle() => setState(() => _current = _nextPhoto());

  void _openViewer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ViewerScreen(photo: _current),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: double.infinity,
                height: 380,
                child: Hero(
                  tag: _current.seed,
                  child: PhotoImage(url: _current.thumbUrl),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'صورة عشوائية: ${_current.seed}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FavoriteButton(seed: _current.seed),
                IconButton(
                  tooltip: 'عرض ملء الشاشة',
                  onPressed: () => _openViewer(context),
                  icon: const Icon(Icons.fullscreen),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _shuffle,
                  icon: const Icon(Icons.shuffle),
                  label: const Text('صورة عشوائية'),
                ),
              ],
            ),
            if (state.isCached(_current.seed))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'محفوظة للمشاهدة دون إنترنت',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
