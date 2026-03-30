import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';

class EmergencyPhotosSection extends ConsumerWidget {
  const EmergencyPhotosSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attachedMedia = ref.watch(
      emergencyPlanStateProvider.select((s) => s.attachedMedia),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'EMERGENCY PHOTOS',
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _MediaPickerButtons(
          onCameraTap: () => _pickImage(ref, source: ImageSource.camera),
          onGalleryTap: () => _pickImage(ref, source: ImageSource.gallery),
          onFileTap: () => _pickFile(ref),
        ),
        if (attachedMedia.isNotEmpty) ...[
          const SizedBox(height: 12),
          _AttachedMediaGrid(media: attachedMedia),
        ],
      ],
    );
  }

  Future<void> _pickImage(WidgetRef ref, {required ImageSource source}) async {
    final service = ref.read(mediaServiceProvider);
    final item = await service.pickImage(source: source);
    if (item != null) {
      ref.read(emergencyPlanStateProvider.notifier).addMedia(media: item);
    }
  }

  Future<void> _pickFile(WidgetRef ref) async {
    final service = ref.read(mediaServiceProvider);
    final item = await service.pickFile();
    if (item != null) {
      ref.read(emergencyPlanStateProvider.notifier).addMedia(media: item);
    }
  }
}

// ---------------------------------------------------------------------------

class _MediaPickerButtons extends StatelessWidget {
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final VoidCallback onFileTap;

  const _MediaPickerButtons({
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.onFileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PickerButton(
          icon: Icons.camera_alt,
          label: 'Camera',
          semanticLabel: 'Capture photo with camera',
          onTap: onCameraTap,
        ),
        const SizedBox(width: 8),
        _PickerButton(
          icon: Icons.photo_library_outlined,
          label: 'Gallery',
          semanticLabel: 'Upload photo from gallery',
          onTap: onGalleryTap,
        ),
        const SizedBox(width: 8),
        _PickerButton(
          icon: Icons.file_upload_outlined,
          label: 'File',
          semanticLabel: 'Attach a file',
          onTap: onFileTap,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _PickerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  const _PickerButton({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: CommonCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 30),
              const SizedBox(height: 4),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _AttachedMediaGrid extends ConsumerWidget {
  final List<MediaItem> media;

  const _AttachedMediaGrid({required this.media});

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
      itemBuilder: (_, index) => _MediaThumbnail(item: media[index]),
    );
  }
}

// ---------------------------------------------------------------------------

class _MediaThumbnail extends ConsumerWidget {
  final MediaItem item;

  const _MediaThumbnail({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: MediaRenderer(media: item),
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
