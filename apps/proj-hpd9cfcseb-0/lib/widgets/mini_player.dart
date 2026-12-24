import 'package:flutter/material.dart';

import '../screens/player_screen.dart';
import '../scope.dart';
import '../store.dart';
import 'book_cover.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final track = store.currentTrack;
    if (track == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerHigh,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(
            value: store.audioProgress(track),
            minHeight: 2,
          ),
          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlayerScreen(trackId: track.id),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 42,
                    child: CoverArt(
                      title: track.title,
                      author: track.author,
                      label: track.isPodcast ? 'بودكاست' : 'كتاب صوتي',
                      colors: track.coverColors,
                      seed: track.id,
                      radius: 8,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          track.isPodcast
                              ? track.author
                              : '${track.author} • ${formatDuration(store.audioPosition)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: store.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                    onPressed: store.togglePlayPause,
                    icon: Icon(
                      store.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق المشغل',
                    onPressed: store.stopAudio,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
