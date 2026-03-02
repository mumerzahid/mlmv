import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/profile_picture.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/state/edit_user.dart';
import 'package:peer_support_mlmv/state/profile_picture.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/DefaultPadding.dart';

Future<XFile?> pickImage(ImageSource source) async {
  final picker = ImagePicker();
  debugPrint(
    "Picking $source, supported: ${picker.supportsImageSource(source)}",
  );

  final image = await picker.pickImage(
    source: source,
    preferredCameraDevice: CameraDevice.front,
    imageQuality: 10,
    maxWidth: 1024,
    maxHeight: 1024,
  );

  if (image == null) {
    return null;
  } else {
    return image;
  }
}

const double _imageSize = 128 * 1.5;

class ProfilePhotoEditor extends HookConsumerWidget {
  const ProfilePhotoEditor({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    final imageWidget = user == null
        ? const SizedBox(width: _imageSize, height: _imageSize)
        : UserAvatar(
            userId: user.uuid,
            size: _imageSize,
          );

    void changePhoto() async {
      final photo = await pickImage(ImageSource.gallery);
      if (photo != null) {
        ref.read(draftProfilePictureProvider.notifier).state =
            LocalProfilePicture(photo);
      }
    }

    return DefaultPadding(
      Wrap(
        direction: Axis.horizontal,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.start,
        spacing: 32,
        runSpacing: 32,
        children: [
          Text(
            "${context.l10n.profile_photo_change}:",
            style: context.headlineStyle,
            textAlign: TextAlign.start,
          ),
          ButtonSemantics(
            onTap: changePhoto,
            label: context.l10n.profile_photo_change,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Material(
                  elevation: 4.0,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: changePhoto,
                    child: SizedBox(
                      width: _imageSize,
                      height: _imageSize,
                      child: imageWidget,
                    ),
                  ),
                ),
                _PhotoButton(context.l10n.profile_photo_change, changePhoto),
              ],
            ),
          ),
          const SizedBox(),
        ],
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton(this.text, this.action);
  final VoidCallback action;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: action,
      child: ExcludeSemantics(
        child: Text(
          text,
          style: context.largeLabelStyle,
        ),
      ),
    );
  }
}
