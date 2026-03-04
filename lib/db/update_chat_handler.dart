import 'package:ferry/typed_links.dart';
import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/db/client.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/chats.data.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/chats.req.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/chats.var.gql.dart';

const addChatHandlerKey = "addChat";
//updates ids and chats
UpdateCacheHandler<GAddChatData, GAddChatVars> addChatHandler =
    (proxy, response) {
  final chat = response.data?.insert_supporter_chats_one;

  if (chat == null) return;

  final chatData = GChatData(
    (b) => b
      ..id = chat.id
      ..supporter_id.value = chat.supporter_id.value
      ..user_id.value = chat.user_id.value,
  );

  proxy.writeFragment(GChatReq((b) => b..idFields = {'id': chat.id}), chatData);

  final newId = GQueryChatIdsData_supporter_chats((b) => b..id = chat.id);

  proxy.updateQuery(
    GQueryChatIdsReq(),
    (ids) => (ids ?? GQueryChatIdsData())
        .rebuild((b) => b..supporter_chats.add(newId)),
  );

  for (final userid in [chat.user_id, chat.supporter_id]) {
    proxy.updateQuery(
      GChatFromUserIdReq((b) => b..vars.user_id.value = userid.value),
      (data) => (data ?? GChatFromUserIdData()).rebuild(
        (b) => b
          ..supporter_chats.add(
            GChatFromUserIdData_supporter_chats(
              (b) => b
                ..id = chat.id
                ..supporter_id.value = chat.supporter_id.value
                ..user_id.value = chat.user_id.value,
            ),
          ),
      ),
    );
  }
};

const deleteChatHandlerKey = "deleteChat";
UpdateCacheHandler<GRemoveChatData, GRemoveChatVars> deleteChatHandler =
    (proxy, response) {
  final chat = response.data?.delete_supporter_chats_by_pk;

  debugPrint("$chat");

  proxy.evict(
    proxy.identify(
      GChatIdData((b) => b..id = response.operationRequest.vars.id),
    )!,
  );

  if (chat == null) return;

  // proxy.writeFragment(GChatReq((b) => b..idFields = {'id': chat.id}), chat);
  proxy.evict(proxy.identify(chat)!);

  final newId = GQueryChatIdsData_supporter_chats((b) => b..id = chat.id);

  proxy.evict(proxy.identify(newId)!);
  // proxy.updateQuery(
  //   GQueryChatIdsReq(),
  //   (ids) => (ids ?? GQueryChatIdsData())
  //       .rebuild((b) => b..supporter_chats.add(newId)),
  // );
  proxy.evict(
    proxy.identify(
      GChatFromUserIdData_supporter_chats(
        (b) => b
          ..id = chat.id
          ..supporter_id.value = chat.supporter_id.value
          ..user_id.value = chat.user_id.value,
      ),
    )!,
  );

  // for (final userid in [chat.user_id, chat.supporter_id]) {

  // }
};
