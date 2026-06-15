import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/AccessibilityConfigButton.dart';
import 'package:peer_support_mlmv/widgets/DefaultScaffold.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class HeaderButtons extends StatelessWidget {
  const HeaderButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.topLeft,
      child: AccessibilityConfigButton(),
    );
  }
}

class Chats extends HookConsumerWidget {
  const Chats({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final chatUser = ref.watch(streamUserProvider);
    debugPrint("Chats build");

    final chats = ref.watch(chatIdsProvider).value;

    if (chats == null) {
      return const CircularProgressIndicator.adaptive();
    }

    // Header with buttons, aligned similarly to _EditProfileHeader
    final headerWithButtons = Semantics(
      explicitChildNodes: true,
      child: Padding(
        padding: AppTheme.pagePaddingScrollable,
        child: Stack(
          children: [
            const Align(
              alignment: Alignment.topLeft,
              child: AccessibilityConfigButton(),
            ),
            Align(
              alignment: Alignment.center,
              child: MergeSemantics(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    top: 64,
                    bottom: 32,
                  ),
                  child: Text(
                    context.l10n.chats_page_title,
                    style: context.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return CustomScrollView(
      primary: true,
      slivers: [
        SliverToBoxAdapter(
          child: headerWithButtons,
        ),
        SliverPadding(
          padding: AppTheme.pagePaddingScrollable
              .add(const EdgeInsets.only(bottom: AppTheme.bottomSpacing)),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => MaxWidthContent(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: ChatListTile(chat_id: chats[index]),
                ),
              ),
              childCount: chats.length,
            ),
          ),
        ),
        if (chats.isEmpty) const SliverToBoxAdapter(child: _NoChatsWidget()),
      ],
    );
  }
}

class _NoChatsWidget extends StatelessWidget {
  const _NoChatsWidget();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          context.l10n.chats_greeting,
          style: context.headlineStyle,
        ),
        const SizedBox(
          height: 16,
        ),
        ElevatedButton.icon(
          onPressed: () {
            context.goTyped(NavigationItem.Supporters.route);
          },
          icon: Icon(NavigationItem.Supporters.inactiveIcon),
          label: Text(
            context.l10n.chats_button,
            style: context.largeLabelStyle,
          ),
        ),
      ],
    );
  }
}

class ChatListTile extends ConsumerWidget {
  const ChatListTile({super.key, required this.chat_id, this.onTap});

  final ChatId chat_id;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatAsync = ref.watch(chatFromIdProvider(chat_id));
    final chat = chatAsync.value;

    if (chat == null) {
      if (chatAsync.hasValue) {
        return const SizedBox.shrink();
      }
      return const Material(child: _LoadingChatListTile());
    }

    if (chat.channel.state == null) {
      return const Material(child: _LoadingChatListTile());
    }

    final content = Semantics.fromProperties(
            properties: buttonSemantics(label: ""),
            child: StreamChannelListTile(
              leading: UserAvatar(
                userId: chat.other_user.uuid,
                size: 48,
              ),
              visualDensity: VisualDensity.comfortable,
              channel: chat.channel,
              title: Text(
                chat.label,
                style: context.largeLabelStyle,
              ),
              onTap: () {
                context.goTyped(
                  NamedRoute.chat,
                  params: [ChatIdParam(chat.id)],
                );
              },
            ),
          );

    return Material(
      child: InkWell(child: content),
    );
  }
}

class _LoadingChatListTile extends StatelessWidget {
  const _LoadingChatListTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          color: AppTheme.lightGreen,
          shape: BoxShape.circle,
        ),
      ),
      title: Container(
        height: 36,
        width: 48,
        decoration: const BoxDecoration(color: AppTheme.lightBlueBg),
        child: const LinearProgressIndicator(color: AppTheme.lightBlueBg),
      ),
      contentPadding: const EdgeInsets.all(8),
    );
  }
}
