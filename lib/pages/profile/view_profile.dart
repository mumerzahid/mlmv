import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:peer_support_mlmv/util/riverpod_ext.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/CustomTraceWidget.dart';
import 'package:peer_support_mlmv/widgets/Tag.dart';

import 'package:peer_support_mlmv/widgets/DefaultPadding.dart';
import 'package:peer_support_mlmv/widgets/big_back_button.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart';

class ChatInfoPage extends ConsumerWidget {
  const ChatInfoPage(this.chatId, {super.key});

  final ChatId chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: implement build
    final user = ref.watch(chatFromIdProvider(chatId)).value?.other_user;
    return user?.uuid.call((uuid) => ViewProfilePage(uuid, chatId: chatId)) ??
        const SizedBox();
  }
}

class ViewProfilePage extends ConsumerWidget {
  const ViewProfilePage(this.userId, {super.key, this.chatId});

  final UserId userId;
  //allows using this page to view a user's profile from a chat
  final ChatId? chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBlocked =
        ref.watch(blockedUsersProvider).value?.contains(userId) ?? false;

    return ref.watch(publicUserProvider(userId)).widgetWhen(
          (user) => Stack(
            children: [
              Material(
                type: MaterialType.transparency,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const BigBackButton(
                      iconSize: 32,
                    ),
                    Expanded(
                      child: _ViewProfileListView(user: user),
                    ),
                  ],
                ),
              ),
              if (!isBlocked)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: _StartAndDeleteChatFAB(
                      user: user,
                      specificChatId: chatId,
                    ),
                  ),
                ),
            ],
          ),
        );
  }
}

class _ViewProfileListView extends ConsumerWidget {
  const _ViewProfileListView({required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBlocked =
        ref.watch(blockedUsersProvider).value?.contains(user.uuid) ?? false;
    final auth = ref.watch(UserAuthNotifierProvider);

    return ListView(
      padding: AppTheme.pagePaddingScrollable,
      children: [
        const SizedBox(height: 64),
        Align(
          alignment: Alignment.center,
          child: UserAvatar(size: 200, userId: user.uuid),
        ),
        DefaultPadding(
          Text(
            user.name,
            style: context.displayStyle,
          ),
        ),
        if (!isBlocked)
          Wrap(
            children: user.tags
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.all(4),
                    child: CompactTagWidget(
                      label: e.getLabel(context.l10n),
                    ),
                  ),
                )
                .toList(),
          ),
        if ((user.is_verified || user.location != null) && !isBlocked)
          DefaultPadding(
            Wrap(
              children: [
                if (user.is_verified)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        AppTheme.qualification_icon,
                        size: 32,
                      ),
                      Text(
                        context.l10n.verified,
                        style: context.headlineStyle,
                      ),
                    ],
                  ),
                if (user.is_verified && user.location != null)
                  const SizedBox(
                    width: 8,
                  ),
                if (user.location != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppTheme.location_icon,
                        size: 32,
                        color: context.theme.colorScheme.secondary,
                      ),
                      Text(
                        user.location!.getLabel(context.l10n),
                        style: context.headlineStyle,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        if (user.bio.isNotEmpty && !isBlocked)
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 16,
            ),
            color: context.theme.cardColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(user.bio)],
            ),
          ),
        if (auth.value != null)
          DefaultPadding(
            Align(
              alignment: !isBlocked ? Alignment.topRight : Alignment.center,
              child: OutlinedButton(
                onPressed: () async {
                  setUserBlocked(ref, user.uuid, !isBlocked);
                },
                style: AppTheme.coloredOutlinedButton(AppTheme.darkRed),
                child: Text(
                  !isBlocked
                      ? context.l10n.block_user
                      : context.l10n.unblock_user,
                ),
              ),
            ),
          ),
        const SizedBox(
          height: AppTheme.bottomSpacing,
        ),
      ]
          .map(
            (e) => MaxWidthContent(SizedBox(width: double.infinity, child: e)),
          )
          .toList(),
    );
  }
}

class _StartAndDeleteChatFAB extends ConsumerWidget {
  const _StartAndDeleteChatFAB({required this.user, this.specificChatId});

  final User user;
  final ChatId? specificChatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // final chat = ref.watch(chatIdsProvider)
    final chatId = ref.watch(chatIdFromUserIdProvider(user.uuid)).value;
    final chatButtonText =
        chatId != null ? context.l10n.resume_chat : context.l10n.start_chat;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end, // Align buttons to the right
      children: [
        // Delete Chat button
        if (specificChatId != null && chatId != null) ...[
          FloatingActionButton.extended(
            icon: const Icon(Icons.delete),
            heroTag: null,
            label: Text(context.l10n.delete_chat),
            backgroundColor: Colors.red,
            onPressed: () {
              () async {
                await deleteChat(ref, specificChatId!);
                // nav.pop();
              }();
            },
          ),
        ],

        const SizedBox(width: 10), // Small space between buttons

        // Start Chat button
        FloatingActionButton.extended(
          icon: Icon(
            Icons.chat,
            color: theme.scaffoldBackgroundColor, // Icon color based on theme
          ),
          heroTag: null,
          label: Text(
            chatButtonText,
            style: TextStyle(
              color: theme.scaffoldBackgroundColor, // Text color based on theme
            ),
          ),
          onPressed: () {
            if (ref.read(currentUserIdProvider).value == user.uuid) {
              showDialog<void>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    icon: const Icon(Icons.self_improvement),
                    title: Text(
                      context.l10n.self_love_dialog_title,
                    ),
                    content: Text(
                      context.l10n.self_love_body,
                    ),
                    actions: [
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.l10n.ok),
                      ),
                    ],
                  );
                },
              );
            } else {
              context.pushTyped(
                NamedRoute.initializing_chat,
                params: [UserIdParam(user.uuid)],
              );
            }
          },
        ),
      ],
    );
  }
}

class StartChatPage extends ConsumerWidget {
  const StartChatPage({super.key, required this.user_id});
  final UserId user_id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter.of(context);

    final result = () async {
      final chatId = await startOrGetChatWithSupporter(ref, user_id);
      router.goTyped(
        NamedRoute.chat,
        params: [ChatIdParam(chatId)],
      );
    }();

    return FutureBuilder(
      future: result,
      builder: (ctx, snapshot) =>
          snapshot.error?.call(
            (err) => CustomTraceWidget(err, stackTrace: snapshot.stackTrace),
          ) ??
          const Center(child: CircularProgressIndicator()),
    );
  }
}
