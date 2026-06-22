import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/media_thumbnail.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
class AttachedMediaGrid extends ConsumerWidget {
  final List<MediaItem> media;

  const AttachedMediaGrid({super.key, required this.media});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: media.length,
      itemBuilder: (_, index) => MediaThumbnail(item: media[index]),
    );
  }
}