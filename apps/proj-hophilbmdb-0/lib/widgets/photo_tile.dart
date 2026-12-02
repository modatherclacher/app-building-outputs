import 'package:flutter/material.dart';

import '../screens/viewer_screen.dart';
import '../state.dart';
import 'favorite_button.dart';
import 'photo_image.dart';

/// بطاقة صورة داخل الشبكة: صورة + زر مفضلة + فتح العرض الكامل.
class PhotoTile extends StatelessWidget {
  const PhotoTile({super.key, required this.photo});

  final Photo photo;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: photo.seed,
            child: PhotoImage(url: photo.thumbUrl),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openViewer(context),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: FavoriteButton(seed: photo.seed, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _openViewer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ViewerScreen(photo: photo),
      ),
    );
  }
}
