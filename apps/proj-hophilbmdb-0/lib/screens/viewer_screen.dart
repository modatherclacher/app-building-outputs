import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../state.dart';
import '../widgets/favorite_button.dart';
import '../widgets/photo_image.dart';

/// العرض ملء الشاشة مع تكبير (قرص بالإصبعين أو نقر مزدوج)،
/// تنزيل للمشاهدة دون إنترنت، ومشاركة الصورة.
class ViewerScreen extends StatefulWidget {
  const ViewerScreen({super.key, required this.photo});

  final Photo photo;

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  final TransformationController _transformation = TransformationController();
  TapDownDetails? _doubleTapDetails;
  bool _busy = false;

  @override
  void dispose() {
    _transformation.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final current = _transformation.value.getMaxScaleOnAxis();
    if (current > 1.5) {
      _transformation.value = Matrix4.identity();
      return;
    }
    final position = _doubleTapDetails?.localPosition ?? Offset.zero;
    _transformation.value = Matrix4.identity()
      ..translateByDouble(position.dx, position.dy, 0, 1)
      ..scaleByDouble(2.5, 2.5, 1, 1)
      ..translateByDouble(-position.dx, -position.dy, 0, 1);
  }

  Future<void> _saveForOffline() async {
    if (_busy) return;
    final state = AppStateScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await state.prefetchOffline(widget.photo.seed);
      messenger.showSnackBar(
        const SnackBar(content: Text('تم حفظ الصورة للمشاهدة دون إنترنت')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('تعذّر تنزيل الصورة، تحقّق من الاتصال')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sharePhoto() async {
    if (_busy) return;
    final state = AppStateScope.of(context);
    setState(() => _busy = true);
    try {
      final bytes = await state.prefetchOffline(widget.photo.seed);
      final file = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}'
        'picsum_${widget.photo.seed}.jpg',
      );
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          title: 'معرض صور',
          text: 'أشارك معك صورة من تطبيق معرض صور',
          files: [XFile(file.path, mimeType: 'image/jpeg')],
        ),
      );
    } catch (_) {
      // عند تعذّر تنزيل الملف نشارك الرابط نصًا.
      await SharePlus.instance.share(
        ShareParams(title: 'معرض صور', text: widget.photo.fullUrl),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('عرض الصورة'),
        actions: [
          FavoriteButton(seed: widget.photo.seed, color: Colors.white),
          IconButton(
            tooltip: 'تنزيل للمشاهدة دون إنترنت',
            onPressed: _busy ? null : _saveForOffline,
            icon: state.isDownloading(widget.photo.seed)
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
          ),
          IconButton(
            tooltip: 'مشاركة',
            onPressed: _busy ? null : _sharePhoto,
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: _handleDoubleTap,
        child: InteractiveViewer(
          transformationController: _transformation,
          minScale: 1,
          maxScale: 6,
          child: SizedBox.expand(
            child: Hero(
              tag: widget.photo.seed,
              child: PhotoImage(url: widget.photo.fullUrl),
            ),
          ),
        ),
      ),
    );
  }
}
