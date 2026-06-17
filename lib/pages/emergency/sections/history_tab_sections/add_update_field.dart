import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/location_provider.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';

class AddUpdateField extends HookConsumerWidget {
  const AddUpdateField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textController = useTextEditingController();
    final attachedImage = useState<MediaItem?>(null);
    final isSubmitting = useState(false);

    Future<void> onAttachPhotoTap() async {
      final service = ref.read(mediaServiceProvider);
      final item = await service.pickImage(
        source: kIsWeb ? ImageSource.gallery : ImageSource.camera,
      );
      if (item != null) {
        attachedImage.value = item;
      }
    }

    void onSend() async {
      final text = textController.text.trim();
      final image = attachedImage.value;

      if (text.isEmpty && image == null) return;
      isSubmitting.value = true;

      await ref.read(emergencyPlanStateProvider.notifier).addEmergencyUpdate(
            message: text.isNotEmpty ? text : null,
            image: image,
            isTrackingEnabled: ref.read(locationTrackingProvider).isTracking,
          );

      if (context.mounted) {
        textController.clear();
        attachedImage.value = null;
        // Close keyboard
        FocusScope.of(context).unfocus();
        isSubmitting.value = false;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (attachedImage.value != null)
          Stack(
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                height: 100,
                width: 100,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade300,
                ),
                child: MediaRenderer(media: attachedImage.value!),
              ),
              Positioned(
                top: -12,
                right: -12,
                child: Semantics(
                  button: true,
                  label: 'Remove attached photo',
                  child: InkResponse(
                    radius: 24,
                    onTap: () => attachedImage.value = null,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        Row(
          children: [
            /// Attach photo
            GestureDetector(
              onTap: onAttachPhotoTap,
              child: Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  kIsWeb ? Icons.photo_library_outlined : Icons.camera_alt_outlined,
                  semanticLabel: kIsWeb
                      ? "click to attach photo from gallery"
                      : "click to attach photo",
                ),
              ),
            ),
            const SizedBox(width: 8),
            /// Text Field
            Expanded(
              child: CommonTextField(
                label: "",
                hint: context.l10n.emergency_add_update_hint,
                controller: textController,
              ),
            ),
            const SizedBox(width: 8),
            /// Send Button
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CommonElevatedButton(
                verticalPadding: 14,
                label: context.l10n.emergency_send_button,
                backgroundColor: AppTheme.emergencyPlanColor,
                foregroundColor: Colors.black,
                borderRadius: 16,
                isLoading: isSubmitting.value,
                onPressed: onSend,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
