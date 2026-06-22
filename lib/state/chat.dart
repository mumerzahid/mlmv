import 'package:ferry/typed_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:peer_support_mlmv/db/client.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/chats.data.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/chats.req.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/schema.schema.gql.dart';
import 'package:peer_support_mlmv/db/update_chat_handler.dart';
import 'package:peer_support_mlmv/model/user.dart' as user;
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/db.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

///Only use this if you don't need to be authenticated
final rawStreamClientProvider = Provider(
  (ref) {
    // final chatPersistentClient = StreamChatPersistenceClient(
    //   logLevel: Level.INFO,
    //   connectionMode: ConnectionMode.regular,
    // );

    return StreamChatClient(
      STREAM_CHAT_API_KEY,
      logLevel: Level.WARNING,
    );
  },
);

///We connect the user here as anywhere we use the client we want to assume the user is connected
final streamClientProvider = StreamProvider((ref) async* {
  final client = ref.watch(rawStreamClientProvider);
  final userAuth = await ref.watch(UserAuthNotifierProvider.future);

  if (userAuth != null) {
    if (client.state.currentUser?.id != userAuth.user_id.value) {
      try {
        await client.connectUser(
          User(id: userAuth.user_id.value),
          userAuth.stream_user_token,
        );
      } on StreamChatError catch (e) {
        if (e.message.contains('User already getting connected')) {
          debugPrint("User already getting connected, skipping...");
        } else {
          rethrow;
        }
      }
    }
    await client.queryChannelsOnline(
      filter: Filter.in_("members", [userAuth.user_id.value]),
      paginationParams: const PaginationParams(limit: 1000),
    );
  } else if (client.state.currentUser != null) {
    debugPrint("DISCONNECTED USER");
    client.disconnectUser();
  }

  yield client;
});
final chatFromIdProvider =
    StreamProvider.family<Chat?, ChatId>((ref, chat_id) async* {
  final dbClient = await ref.watch(ferryClientProvider.future);
  final streamChatClient = await ref.watch(streamClientProvider.future);

  final channel = streamChatClient.channel("messaging", id: chat_id.channel_id);
  if (!streamChatClient.state.channels.containsKey(channel.cid)) {
    try {
      await channel.query(
        state: false,
        preferOffline: true,
      );
    } catch (e) {
      debugPrint("Error querying channel: $e");
      yield null;
      return;
    }
  }

  if (channel.state == null) {
    debugPrint("Channel ${chat_id.channel_id} is not initialized");
    yield null;
    return;
  }

  List<String?> members;
  try {
    members =
        (await channel.queryMembers()).members.map((e) => e.userId).toList();
  } catch (e) {
    debugPrint("Error querying channel members: $e");
    yield null;
    return;
  }

  final userId = await ref.watch(currentUserIdProvider.future);

  getUser(Guuid id) async =>
      await ref.watch(publicUserProvider(user.UserId(id.value)).future);

  yield* dbClient
      .watch(
    GChatFromIdReq((b) => b..vars.id = chat_id.id),
  )
      .asyncMap(
    (event) async {
      final GChat? chatFromDb = event.supporter_chats_by_pk;

      if (chatFromDb == null) {
        return null;
      }

      final user = await getUser(chatFromDb.user_id);
      final supporter = await getUser(chatFromDb.supporter_id);

      final userIsMe = chatFromDb.user_id.value == userId?.value;

      final constructor =
          userIsMe ? ChatRequestingSupport.new : ChatProvidingSupport.new;

      final chat = constructor(
        ChatId(chatFromDb.id),
        user,
        supporter,
        channel,
      );

      final dbMembers =
          [user.uuid, supporter.uuid].map((e) => e.value).toList();

      // debugPrint("${members}, $dbMembers");
      if (!dbMembers.all((t) => members.contains(t))) {
        debugPrint("memb: $members, db: $dbMembers");
        debugPrint("Deleting chat $chat_id");
        await _deleteDbChat(dbClient, chat_id);
        return null;
      }

      return chat;
    },
  );
});

///Chat ids for the current user
///Autodisposing as it's a simple request that we want to allow to be refetched
final chatIdsProvider = StreamProvider((ref) async* {
  final dbClient = await ref.watch(ferryClientProvider.future);
  final userId = await ref.watch(currentUserIdProvider.future);
  debugPrint("Getting chat ids");

  if (userId == null) {
    yield <ChatId>[];
    return;
  }

  yield* dbClient
      .watch(
        GChatFromUserIdReq(
          (b) => b
            ..vars.user_id.value = userId.value
            ..fetchPolicy = FetchPolicy.CacheAndNetwork,
        ),
      )
      .map(
        (event) => event.supporter_chats.map((p0) => ChatId(p0.id)).toList(),
      );
});

final chatIdFromUserIdProvider =
    StreamProvider.family<ChatId?, user.UserId>((ref, user_id) async* {
  final client = await ref.watch(ferryClientProvider.future);

  debugPrint("Getting chat id for user $user_id");

  final userAuth = await ref.watch(UserAuthNotifierProvider.future);

  // debugPrint(client.storeToString());

  if (userAuth == null) {
    yield null;
  } else {
    yield* client
        .watch(
          GChatFromUserIdReq(
            (b) => b
              ..vars.user_id.value = user_id.value
              ..fetchPolicy = FetchPolicy.CacheAndNetwork,
          ),
        )
        .map(
          (event) => event.supporter_chats.firstOrNull?.id.call(ChatId.new),
        )
        .map((e) {
      debugPrint("Chat id for user $user_id is $e");
      return e;
    });
  }
});

//call to start a channel with the given supporter
Future<ChatId> startOrGetChatWithSupporter(
  WidgetRef ref,
  user.UserId supporterId,
) async {
  final streamClient = await ref.read(streamClientProvider.future);
  final ferryClient = await ref.read(ferryClientProvider.future);
  final userId = await ref.read(currentUserIdProvider.future);

  final existingChat = await ferryClient.get(
    GChatFromSupporterIdReq(
      (b) => b
        ..vars.supporter_id.value = supporterId.value

        ///Force network fetch to avoid being out of sync. This is an important query.
        ..fetchPolicy = FetchPolicy.NetworkOnly,
    ),
  );

  debugPrint("${existingChat.toJson()}");

  final chatDbId = existingChat.supporter_chats.firstOrNull?.id ??
      (await ferryClient.get(
        GAddChatReq(
          (b) => b
            ..vars.user_id.value = userId?.value
            ..vars.supporter_id.value = supporterId.value
            ..updateCacheHandlerKey = addChatHandlerKey,
        ),
      ))
          .insert_supporter_chats_one!
          .id;

  // ferryClient.addChat(GChatData(
  //   (b) => b
  //     ..id = chatDbId
  //     ..supporter_id.value = supporterId.value
  //     ..user_id.value = userId?.value,
  // ));

  final chatId = ChatId(chatDbId);

  if (userId == null) {
    throw Exception("User not authenticated");
  } else {
    // await streamClient.queryChannel(
    //   'messaging',
    //   channelId: chatId.channel_id,
    //   channelData:
    // );
    await streamClient.channel(
      "messaging",
      id: chatId.channel_id,
      extraData: {
        'members': [userId.value, supporterId.value],
      },
    ).query(preferOffline: true);

    // await channel.query(preferOffline: true);

    return chatId;
  }
}

Future<void> _deleteDbChat(GraphQlClient ferry, ChatId chatId) async {
  await ferry.get(
    GRemoveChatReq(
      (b) => b
        ..vars.id = chatId.id
        ..updateCacheHandlerKey = deleteChatHandlerKey,
    ),
  );
  // final deletedChat = resp.delete_supporter_chats_by_pk;
  // if (deletedChat != null) {
  //   ferry.evict(GChatIdData((b) => b..id = deletedChat.id));
  // }

  // return deletedChat;
}

Future<void> deleteChat(
  WidgetRef ref,
  ChatId chatId,
) async {
  final streamClient = await ref.read(streamClientProvider.future);
  final ferryClient = await ref.read(ferryClientProvider.future);

  await _deleteDbChat(ferryClient, chatId);

  final channel = streamClient.channel("messaging", id: chatId.channel_id);
  await streamClient.deleteChannel(channel.id!, "messaging");
}
