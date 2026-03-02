import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/api/files.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/schema.schema.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/users.req.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/users.var.gql.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/state/db.dart';
import 'package:peer_support_mlmv/state/profile_picture.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:http/http.dart' as http;

final draftHasChanges = FutureProvider((ref) async {
  final draft = ref.watch(userDraftProvider);
  final current = await ref.watch(currentUserInfoNetworkProvider.future);

  return (draft != null && draft != current) ||
      ref.watch(draftProfilePictureProvider) != null;
});

final currentUserProvider = FutureProvider<User?>(
  (ref) async =>
      ref.watch(userDraftProvider) ??
      (await ref.watch(currentUserInfoNetworkProvider.future)),
);

//Only use this if you want to edit the state of the users draft
final userDraftProvider = NotifierProvider<UserDraftNotifier, User?>(
  UserDraftNotifier.new,
);

///Keeps the draft state
///If the user is not in a draft, this will be null
class UserDraftNotifier extends Notifier<User?> {
  @override
  User? build() {
    return null;
  }

  bool get isDraftMode =>
      state != null || ref.watch(draftProfilePictureProvider) != null;

  ///Discard the current draft
  void discard() {
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(draftProfilePictureProvider.notifier).state = null;
    state = null;
  }

  ///Get current state or
  Future<User?> draftOrCurrentState() async {
    return state ?? (await ref.read(currentUserInfoNetworkProvider.future));
  }

  void _set_tag_selected(Tag selectedTag, bool selected) async {
    state = (await draftOrCurrentState()).call(
      (user) {
        if (selected) {
          return user?.copyWith(tags: user.tags + [selectedTag]);
        } else {
          return user?.copyWith(
            tags:
                user.tags.where((tag) => tag.name != selectedTag.name).toList(),
          );
        }
      },
    );
  }

  void set_name(String name) async {
    state = (await draftOrCurrentState()).call(
      (user) => user?.copyWith(name: name),
    );
  }

  void set_is_supporter(bool isSupporter) async {
    state = (await draftOrCurrentState())
        .call((value) => value?.copyWith(is_supporter: isSupporter));
  }

  void set_location(Location? location) async {
    state = (await draftOrCurrentState()).call(
      (user) => user?.copyWith(location: location),
    );
  }

  void set_bio(String bio) async {
    state = (await draftOrCurrentState())
        .call((value) => value?.copyWith(bio: bio));
  }

  void set_tag(Tag tag, bool selected) {
    if (selected) {
      add_tag(tag);
    } else {
      remove_tag(tag);
    }
  }

  // void set_photo(LocalProfilePicture photo) async {
  //   state = (await draftOrCurrentState())
  //       .call((value) => value?.copyWith(picture: photo));
  // }

  void add_tag(Tag tag) async {
    _set_tag_selected(tag, true);
  }

  void remove_tag(Tag tag) async {
    _set_tag_selected(tag, false);
  }

  ///Apply the changes to the server and discard the draft
  ///Apply the changes to the server and discard the draft
  Future<void> apply() async {
    final client = await ref.read(ferryClientProvider.future);
    final draft = state;
    final curUser = await ref.read(currentUserInfoNetworkProvider.future);
    final auth = await ref.read(UserAuthNotifierProvider.future);
    final draftPicture = ref.read(draftProfilePictureProvider);

    FocusManager.instance.primaryFocus?.unfocus();

    if (curUser == null) {
      debugPrint("User is not logged in, discarding");
      discard();
      return;
    }

    final imageFuture = () async {
      if (draftPicture != null && auth != null) {
        final uploadUrl = await FilesApi.tryGetUploadUrl(auth, curUser.uuid);
        final uploadFile = draftPicture.file;
        if (uploadUrl == null) {
          throw Exception("Failed to get upload url");
        }
        final uploadResponse = await http.put(
          uploadUrl,
          headers: {
            if (uploadFile.mimeType != null)
              "Content-Type": uploadFile.mimeType!,
          },
          body: await uploadFile.readAsBytes(),
        );
        if (uploadResponse.statusCode == 200) {
          debugPrint("Upload successful");
          ref.read(localProfilePictureOverrideProvider.notifier).state =
              draftPicture;
          ref.read(draftProfilePictureProvider.notifier).state = null;
        } else {
          debugPrint("Upload failed: ${uploadResponse.body}");
        }
      }
    }();

    if (draft == null) {
      debugPrint("No changes to apply, discarding");
      await imageFuture;
      discard();
      return;
    }

    if (draft.uuid != curUser.uuid) {
      debugPrint("User has changed, discarding");
      discard();
      return;
    }

    // ignore: unused_local_variable
    final response = await client.get(
      GUpdateUserReq((b) => b..vars.update(draft.buildUpdateInput)),
    );

    await imageFuture;

    // Invalidate the actual data source first
    ref.invalidate(publicUserProvider(curUser.uuid));
    ref.invalidate(currentUserInfoNetworkProvider);

    // Wait for fresh data
    await ref.read(currentUserInfoNetworkProvider.future);

    // Now discard
    discard();
  }
}

extension InputBuilders on User {
  void buildUpdateInput(GUpdateUserVarsBuilder b) {
    b.user_id.value = uuid.value;

    b.info.name = name;
    b.info.bio = bio;
    b.info.is_supporter = is_supporter;
    b.info.is_qualified = is_verified;
    b.info.locode = location?.locode;

    b.tags.addAll(
      tags.map(
        (e) => Gusers_tags_insert_input(
          (b) => b
            ..tag = e.tagID
            ..user_id.value = uuid.value,
        ),
      ),
    );
  }
}
