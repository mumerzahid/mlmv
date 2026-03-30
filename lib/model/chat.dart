import 'package:peer_support_mlmv/model/user.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream;

class ChatId {
  final int id;
  String get channel_id => "chat-$id";

  const ChatId(this.id);

  @override
  String toString() {
    return id.toString();
  }
}

ChatId chatIdFromChannelId(String channelId) {
  int id = int.parse(channelId.split("-")[1]);
  return ChatId(id);
}

///A chat is valid only if it exists on the database and in stream chat
///This utility class is hydrated with user data
sealed class Chat {
  final ChatId id;

  ///normally a user
  final User requester;

  ///always a supporter
  final User provider;

  User get other_user;

  final stream.Channel channel;

  String get label => "Chat with ${other_user.name}";

  const Chat(this.id, this.requester, this.provider, this.channel);

  @override
  String toString() {
    return 'Chat(id: $id, user: $requester, supporter: $provider, channel: $channel)';
  }
}

class ChatRequestingSupport extends Chat {
  ///Chat is this class if the current user initiated the conversation.
  ///
  ///This normally means they are a regular user and the other user is a supporter
  ///But it can also mean that both users are supporters.
  const ChatRequestingSupport(
    super.id,
    super.requester,
    super.provider,
    super.channel,
  );

  @override
  User get other_user => provider;

  @override
  String toString() {
    return "ChatWithSupporter(${super.toString()})";
  }
}

class ChatProvidingSupport extends Chat {
  ///Chat is this class if the current user did not initiate the conversation.
  ///The current user (the supporter) is expected to support the other chat user
  const ChatProvidingSupport(
    super.id,
    super.requester,
    super.provider,
    super.channel,
  );

  @override
  User get other_user => requester;

  @override
  String toString() {
    return "ChatWithUser(${super.toString()})";
  }
}
