import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peer_support_mlmv/pages/emergency/attached_media_grid.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:peer_support_mlmv/widgets/picker_button.dart';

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
          AttachedMediaGrid(media: attachedMedia),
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
        PickerButton(
          icon: Icons.camera_alt,
          label: 'Camera',
          semanticLabel: 'Capture photo with camera',
          onTap: onCameraTap,
        ),
        const SizedBox(width: 8),
        PickerButton(
          icon: Icons.photo_library_outlined,
          label: 'Gallery',
          semanticLabel: 'Upload photo from gallery',
          onTap: onGalleryTap,
        ),
      ],
    );
  }
}
