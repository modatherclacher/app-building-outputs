import 'package:flutter/material.dart';

/// صورة شبكية (https) مع حالات تحميل وخطأ وإعادة محاولة.
class PhotoImage extends StatefulWidget {
  const PhotoImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
  });

  final String url;
  final BoxFit fit;

  @override
  State<PhotoImage> createState() => _PhotoImageState();
}

class _PhotoImageState extends State<PhotoImage> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      '${widget.url}#$_attempt',
      fit: widget.fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        return Center(
          child: CircularProgressIndicator(
            value: total != null && total > 0
                ? progress.cumulativeBytesLoaded / total
                : null,
            strokeWidth: 2,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 28),
              const SizedBox(height: 4),
              const Text('تعذّر تحميل الصورة', textAlign: TextAlign.center),
              IconButton(
                tooltip: 'إعادة المحاولة',
                onPressed: () => setState(() => _attempt++),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        );
      },
    );
  }
}
