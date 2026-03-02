import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/api/files.dart';
import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/model/profile_picture.dart';
import 'package:peer_support_mlmv/state/auth.dart';

final profilePictureProvider =
    FutureProvider.family<ProfilePicture?, UserId>((ref, userId) async {
  final picture = ((await ref.watch(currentUserIdProvider.future)) == userId
          ? (ref.watch(draftProfilePictureProvider) ??
              ref.watch(localProfilePictureOverrideProvider))
          : null) ??
      await FilesApi.getProfilePicture(
        userId,
        await ref.watch(UserAuthNotifierProvider.future),
      );

  return picture;
});

final localProfilePictureOverrideProvider =
    StateProvider<LocalProfilePicture?>((ref) => null);

final draftProfilePictureProvider =
    StateProvider<LocalProfilePicture?>((ref) => null);
