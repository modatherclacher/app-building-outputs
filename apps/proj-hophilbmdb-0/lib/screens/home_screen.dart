import 'package:flutter/material.dart';

import '../state.dart';
import '../widgets/photo_tile.dart';

/// الشاشة الرئيسية: شبكة صور بتمرير لا نهائي من Lorem Picsum.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _controller = ScrollController();
  final List<Photo> _photos = <Photo>[];

  static const int _batchSize = 24;
  int _nextSeed = 0;
  bool _loadingBatch = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_controller.hasClients && _controller.position.extentAfter < 800) {
      _loadMore();
    }
  }

  /// يضيف دفعة صور جديدة (روابط Picsum مبذورة) لتحقيق التمرير اللانهائي.
  void _loadMore() {
    if (_loadingBatch) return;
    _loadingBatch = true;
    setState(() {
      for (var i = 0; i < _batchSize; i++) {
        _photos.add(Photo(seed: 'p${_nextSeed++}'));
      }
      _loadingBatch = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return GridView.builder(
      controller: _controller,
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: state.gridColumns,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.72,
      ),
      itemCount: _photos.length + 1,
      itemBuilder: (context, index) {
        if (index >= _photos.length) {
          return const Center(child: CircularProgressIndicator());
        }
        return PhotoTile(photo: _photos[index]);
      },
    );
  }
}
