import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/user.dart' as UserModel;
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/pages/chat/record_button.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/big_back_button.dart';
import 'package:peer_support_mlmv/widgets/custom_stream_message_input.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart';
import 'package:stack_trace/stack_trace.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

enum AttachmentInfo {
  voicenote("voicenote");

  final String code;
  const AttachmentInfo(this.code);
}

UserModel.User? toModelUser(WidgetRef ref, User user) {
  return user.id.call(
    (userid) => ref.read(publicUserProvider(UserModel.UserId(userid))).value,
  );
}

/// Displays the list of messages inside the channel
class ChatPage extends HookConsumerWidget {
  const ChatPage({super.key, required this.chat_id});

  final ChatId chat_id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('ChatPage.build $chat_id');

    final chatAsync = ref.watch(chatFromIdProvider(chat_id));
    final chat = chatAsync.value;

    if (chat == null) {
      if (chatAsync.hasValue) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final gr = GoRouter.of(context);
          if (gr.canPop()) {
            gr.pop();
          } else {
            context.goTyped(NamedRoute.chats);
          }
        });
      }
      return const Center(child: CircularProgressIndicator());
    }

    // final streamUser = StreamChat.of(context).currentUser;
    // final UserModel.User? currentUser =
    //     streamUser != null ? toModelUser(ref, streamUser) : null;

    return StreamChannel(
      channel: chat.channel,
      showLoading: false,
      child: Scaffold(
        appBar: ChatHeader(chat: chat),
        body: Column(
          children: <Widget>[
            Expanded(
              child: StreamMessageListView(
                emptyBuilder: (context) {
                  final hasRequestedChat = chat is ChatRequestingSupport;

                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 600,
                        ),
                        child: Text(
                          hasRequestedChat
                              ? context.l10n.chat_onboard_supporter
                              : context.l10n.chat_onboard_user,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
                messageBuilder: (context, details, messages, defaultMessage) {
                  final messageUser = toModelUser(ref, details.message.user!);
                  return Semantics(
                    label:
                        "${details.isMyMessage ? "I sent" : "${messageUser?.name ?? ""} sent"} ${messages.length > 1 ? "s" : ""} '${details.message.text}' at",
                    child: MaxWidthContent(
                      defaultMessage.copyWith(
                        userAvatarBuilder: (p0, p1) =>
                            messageUser?.call(
                              (p0) => UserAvatar(
                                userId: p0.uuid,
                                size: 32,
                              ),
                            ) ??
                            const SizedBox(),
                        bottomRowBuilderWithDefaultWidget:
                            (p0, p1, bottomRow) => bottomRow.copyWith(
                          usernameBuilder: (p0, message) => Text(
                            messageUser?.name ?? "",
                          ),
                        ),
                        // customAttachmentBuilders: {
                        //   AttachmentInfo.voicenote.code:
                        //       (context, defaultMessage, attachments) {
                        //     final url = attachments.first.assetUrl;
                        //     late final Widget widget;
                        //     if (url == null) {
                        //       widget = const AudioLoadingMessage();
                        //     } else {
                        //       widget = AudioPlayerMessage(
                        //         source: AudioSource.uri(Uri.parse(url)),
                        //         id: defaultMessage.id,
                        //       );
                        //     }
                        //     return SizedBox(
                        //       width: 250,
                        //       height: 50,
                        //       child: widget,
                        //     );
                        //   },
                        // },
                      ),
                    ),
                  );
                },
              ),
            ),
            // _CustomStreamMessageInput(),
            const CustomStreamMessageInput(
              shouldKeepFocusAfterMessage: false,
              enableMentionsOverlay: false,
              enableActionAnimation: false,
              showCommandsButton: false,
              actions: [
                // RecordButton(
                //   onRecordingComplete: (data) => _sendVoiceMessage(context, data),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ChatHeader extends ConsumerWidget implements PreferredSizeWidget {
  const ChatHeader({
    super.key,
    required this.chat,
  });

  final Chat chat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    viewProfile() {
      context.goTyped(
        NamedRoute.chatInfo,
        params: [ChatIdParam(chat.id)],
      );
    }

    return StreamChannelHeader(
      title: Text(chat.label),
      onTitleTap: viewProfile,
      leading: const BigBackButton(),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 5.0),
          child: Semantics(
            label:
                context.l10n.view_this_chat, // Keep original label for avatar
            button: true,
            child: InkWell(
              onTap: viewProfile,
              child: UserAvatar(
                userId: chat.other_user.uuid,
                size: 48,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  final Size preferredSize = const Size.fromHeight(kToolbarHeight);
}

class _CustomStreamMessageInput extends HookWidget {
  const _CustomStreamMessageInput();

  void _onSendMessage() {}

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: ShapeDecoration(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                    side: BorderSide(color: AppTheme.outlineGrey),
                  ),
                ),
                child: StreamMessageTextField(
                  onChanged: (value) {
                    debugPrint('StreamMessageTextField.onChanged $value');
                  },
                ),
              ),
            ),
            StreamMessageSendButton(onSendMessage: _onSendMessage),
          ],
        ),
      ),
    );
  }
}

void _sendVoiceMessage(BuildContext context, Uint8List data) async {
  debugPrint('Recording finished with ${data.length} bytes');

  assert(data.isNotEmpty);

  final response = await Chain.capture(
    () => StreamChannel.of(context).channel.sendMessage(
          Message(
            attachments: [
              Attachment(
                type: AttachmentInfo.voicenote.code,
                file: AttachmentFile(
                  bytes: data,
                  name: "sound${data.length}.$RECORD_FILE_EXT",
                  size: data.length,
                ),
              ),
            ],
          ),
        ),
  );

  debugPrint('RECORDING_FINISHED: Response: ${response.message.toString()}');
}
