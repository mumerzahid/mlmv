import 'package:ferry/ferry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/db/blocking_handler.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/block_user.req.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/users.data.gql.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:flutter/widgets.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/users.req.gql.dart';
import 'package:peer_support_mlmv/state/db.dart';

User userFromFragment(
  GUserFragment data,
) {
  return User(
    uuid: UserId(data.id.value),
    name: data.name ?? "",
    is_supporter: data.is_supporter,
    tags: data.tags
        .map((tagData) {
          // Find the tag with the matching ID, or null if not found
          final parsedTag = tryParseTagFromName(tagData.tag);
          if (parsedTag == null) {
            debugPrint("Failed to parse tag: ${tagData.tag}");
          }
          return parsedTag;
        })
        .nonNulls
        .toList(),
    bio: data.bio ?? "",
    is_verified: data.is_qualified,
    location: data.locode?.call(tryParseLocation).mapLeft((a) {
      debugPrint("Failed to parse location: $a");
    }).toNullable(),
    is_mod: data.is_mod,
    is_admin: data.is_admin,
  );
}

final filteredSupportersProvider = FutureProvider.autoDispose((ref) async {
  final supporters = await ref.watch(supportersProvider.future);
  final filters = ref.watch(discoverFilterProvider);

  final supportersAndMatch = supporters
      .map(
        (supporter) => (supporter, filters.matchPointsForUser(supporter)),
      )
      .toList();
  supportersAndMatch.sort((a, b) => b.$2.compareTo(a.$2));

  final filteredSupporters = supportersAndMatch
      .where((element) => 0 < element.$2)
      .map((e) => e.$1)
      .toList();

  return filteredSupporters;
});

final _databaseSupportersProvider = StreamProvider((ref) async* {
  debugPrint("Building getSupportersProvider");

  final client = await ref.read(ferryClientProvider.future);

  yield* client.watch(
    GQueryAllSupportersReq((b) => b..fetchPolicy = FetchPolicy.CacheAndNetwork),
  );
});

final supportersProvider = FutureProvider.autoDispose<List<User>>((ref) async {
  final resp = await ref.watch(_databaseSupportersProvider.future);

  debugPrint("Supporters response");

  return resp.users
      //fix for when is_supporter is changed in cache
      .where((p0) => p0.is_supporter)
      .map(
        (supporter) => userFromFragment(supporter),
      )
      .toList();
});
/// For Logging all supporters to the console Start
/// Debug-only: logs every peer supporter and filtered subset to the console.
Future<void> debugPrintAllSupporters(WidgetRef ref) async {
  if (!kDebugMode) return;

  try {
    final allSupporters = await ref.read(supportersProvider.future);
    final filteredSupporters = await ref.read(filteredSupportersProvider.future);

    debugPrint('=== ALL PEER SUPPORTERS (${allSupporters.length}) ===');
    for (final user in allSupporters) {
      debugPrint(_supporterDebugLine(user));
    }

    debugPrint(
      '=== FILTERED PEER SUPPORTERS (${filteredSupporters.length}) ===',
    );
    for (final user in filteredSupporters) {
      debugPrint(_supporterDebugLine(user));
    }
  } catch (e, stack) {
    debugPrint('Failed to print peer supporters: $e');
    debugPrint('$stack');
  }
}

String _supporterDebugLine(User user) {
  return '''
--- ${user.name} ---
  id:       ${user.uuid.value}
  verified: ${user.is_verified}
  location: ${user.location?.locode ?? 'none'}
  bio:      ${user.bio.isEmpty ? '(empty)' : user.bio}
  tags:     ${user.tags.isEmpty ? '(none)' : user.tags.map((t) => t.name).join(', ')}
  is_mod:   ${user.is_mod}
  is_admin: ${user.is_admin}
''';
}
/// For Logging all supporters to the console End

///Errors if the user is not found or access is denied
final publicUserProvider =
    StreamProviderFamily<User, UserId>((ref, user_id) async* {
  if (user_id.value == '_') {
    yield User(
      uuid: user_id,
      name: 'System',
      is_supporter: false,
      tags: [],
      bio: 'Onboarding user',
      is_verified: false,
      location: null,
    );
    return;
  }

  final client = await ref.read(ferryClientProvider.future);

  final request = GQueryUserReq(
    (b) => b
      ..vars.id.value = user_id.value
      ..fetchPolicy = FetchPolicy.NetworkOnly,
  );

  try {
    await for (final queryData in client.watch(request)) {
      final userData = queryData.users_by_pk;

      if (userData != null) {
        yield userFromFragment(userData);
      } else {
        throw Exception("User $user_id not found.");
      }
    }
  } catch (e) {
    throw Exception("Failed to get user $user_id: $e");
  }
});

final blockedUsersProvider = StreamProvider<Set<UserId?>>((ref) async* {
  final client = await ref.read(ferryClientProvider.future);
  final userId = (await ref.watch(currentUserIdProvider.future));

  if (userId == null) {
    yield {};
  } else {
    yield* client
        .watch(
          GQueryBlocksReq(
            (b) => b
              ..vars.user_id.value = userId.value
              ..fetchPolicy = FetchPolicy.CacheAndNetwork,
          ),
        )
        .map(
          (event) => event.users_blocks
              .map((p0) => UserId(p0.blocked_user_id.value))
              .toSet(),
        );
  }
});

Future<void> setUserBlocked(
  WidgetRef ref,
  UserId blockingUserId,
  bool block,
) async {
  final ferry = await ref.read(ferryClientProvider.future);
  final myUserId = await ref.watch(currentUserIdProvider.future);

  if (block) {
    final existingChatId =
        ref.read(chatIdFromUserIdProvider(blockingUserId)).value;
    if (existingChatId != null) deleteChat(ref, existingChatId);
  }

  final resp = block
      ? (await ferry.get(
          GBlockUserReq(
            (b) => b
              ..vars.blocking_user_id.value = blockingUserId.value
              ..vars.my_user_id.value = myUserId!.value
              ..updateCacheHandlerKey = blockUserHandlerKey,
          ),
        ))
          .insert_users_blocks_one
      : (await ferry.get(
          GUnblockUserReq(
            (b) => b
              ..vars.blocking_user_id.value = blockingUserId.value
              ..vars.my_user_id.value = myUserId!.value
              ..updateCacheHandlerKey = unblockUserHandlerKey,
          ),
        ))
          .delete_users_blocks_by_pk;

  // ref.read(ferrySt)

  debugPrint("$resp");
}
