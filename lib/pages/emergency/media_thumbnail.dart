import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/emergency_image_renderer.dart';
import 'package:peer_support_mlmv/state/media_service.dart';

class MediaThumbnail extends ConsumerWidget {
  final MediaItem item;

  const MediaThumbnail({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: EmergencyImageRenderer(mediaItem: item),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: Semantics(
            label: 'Remove attachment ${item.name ?? ""}',
            button: true,
            child: GestureDetector(
              onTap: () => ref
                  .read(emergencyPlanStateProvider.notifier)
                  .removeMedia(media: item),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(2),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}