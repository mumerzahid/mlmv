import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/state/profile_picture.dart';

class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    required this.size,
    required this.userId,
  });

  final double size;
  final UserId userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;

    final defaultImage =
        Icon(Icons.face, size: size, color: userId.generateColor(brightness));

    final picture = ref.watch(profilePictureProvider(userId)).value;

    final image = picture?.getImage();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Colors.transparent,
      foregroundImage: image,
      onForegroundImageError: image != null
          ? (exception, stackTrace) {
              debugPrint("Profile image load failed for $userId: $exception");
            }
          : null,
      child: defaultImage,
    );
  }
}
