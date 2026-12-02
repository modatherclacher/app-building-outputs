import 'package:flutter/material.dart';

import '../state.dart';

/// زر تبديل حالة المفضلة لصورة معيّنة.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.seed, this.color});

  final String seed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isFavorite = state.isFavorite(seed);
    return IconButton(
      tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
      onPressed: () => state.toggleFavorite(seed),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? (color ?? Colors.redAccent) : color,
      ),
    );
  }
}
