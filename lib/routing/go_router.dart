import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/pages/auth/AuthRequiredWidget.dart';
import 'package:peer_support_mlmv/pages/chat/chat_page.dart';
import 'package:peer_support_mlmv/pages/chat/chats_page.dart';
import 'package:peer_support_mlmv/pages/discover/discover_page.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/forum_page.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/post_widget.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/post_page.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/response_widget.dart';
import 'package:peer_support_mlmv/pages/admin/admin_console.dart';
import 'package:peer_support_mlmv/pages/profile/edit_profile.dart';
import 'package:peer_support_mlmv/pages/profile/view_profile.dart';
import 'package:peer_support_mlmv/pages/emergency/emergency_module_dashboard.dart';
import 'package:peer_support_mlmv/pages/emergency/emergency_guest_chat_page.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/declare_emergency_view.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_guest_invite_token.dart';
import 'package:peer_support_mlmv/widgets/DefaultScaffold.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

enum ParamId {
  user_id,
  chat_id,
  post_id,
  response_id;

  @override
  String toString() => name;
}

sealed class NamedParam {
  const NamedParam();

  Map<String, String> toParams();
}

class UserIdParam extends NamedParam {
  final UserId userid;
  const UserIdParam(this.userid);

  static UserId parse(Map<String, String> params) =>
      UserId(params[ParamId.user_id.name]!);

  @override
  Map<String, String> toParams() => {ParamId.user_id.name: userid.value};
}

class ChatIdParam extends NamedParam {
  final ChatId id;
  const ChatIdParam(this.id);

  static ChatId parse(Map<String, String> params) =>
      ChatId(int.parse(params[ParamId.chat_id.name]!));

  @override
  Map<String, String> toParams() => {ParamId.chat_id.name: id.id.toString()};
}

class PostIdParam extends NamedParam {
  final PostId id;
  const PostIdParam(this.id);

  static PostId parse(Map<String, String> params) => PostId(params['post_id']!);

  @override
  Map<String, String> toParams() => {ParamId.post_id.name: id.id.toString()};
}

class ResponseIdParam extends NamedParam {
  final ResponseId id;
  const ResponseIdParam(this.id);

  static ResponseId parse(Map<String, String> params) =>
      ResponseId(params[ParamId.response_id.name]!);

  @override
  Map<String, String> toParams() => {
        ParamId.response_id.name: id.toString(),
      };
}

enum NamedRoute {
  home('home'),
  forum('forum'),
  post('post'),
  response('response'),
  edit_profile('edit_profile'),
  profile('profile'),
  admin_console('admin_console'),
  chats('chats'),
  chat('chat'),
  chatInfo('info'),
  emergency('emergency'),
  declare_emergency('declare_emergency'),
  emergency_guest('emergency_guest'),
  initializing_chat('start_chat');

  final String name;
  const NamedRoute(this.name);

  GoRoute build({
    required Widget Function(BuildContext, GoRouterState) builder,
    List<RouteBase> routes = const <RouteBase>[],
    required String path,
  }) =>
      GoRoute(
        path: path,
        builder: (ctx, state) =>
            DefaultScaffold(BgContainer(builder(ctx, state))),
        name: name,
        routes: routes,
      );
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  observers: [
    SentryNavigatorObserver(),
  ],
  routes: [
    // Standalone guest chat — no DefaultScaffold / no Auth0.
    GoRoute(
      path: '/emergency/guest',
      name: NamedRoute.emergency_guest.name,
      builder: (context, state) {
        // Prefer GoRouter query, fall back to browser Uri.base (web cold start).
        final invite = resolveGuestInviteFromUris([
          state.uri,
          Uri.base,
        ]);
        return EmergencyGuestChatPage(
          sessionId: invite?.sessionId ?? '',
          prefillName: invite?.name,
        );
      },
    ),
    // Legacy invite path → guest chat (re-pack as opaque token when possible).
    GoRoute(
      path: '/emergency/join',
      redirect: (context, state) {
        final invite = resolveGuestInviteFromUris([
          state.uri,
          Uri.base,
        ]);
        if (invite == null) return '/emergency/guest';
        final token = encodeGuestInviteToken(
          sessionId: invite.sessionId,
          name: invite.name,
        );
        return Uri(
          path: '/emergency/guest',
          queryParameters: {'invite': token},
        ).toString();
      },
    ),
    NamedRoute.home.build(
      path: '/',
      builder: (context, state) => const DiscoverPage(),
      routes: [
        NamedRoute.forum.build(
          path: 'forum',
          builder: (context, state) => const ForumPage(),
          routes: [
            NamedRoute.post.build(
              path: ':${ParamId.post_id}',
              builder: (context, state) {
                final responseIdParam =
                    state.pathParameters[ParamId.response_id.name];

                return PostPage(
                  postId: PostIdParam.parse(state.pathParameters),
                  focusedResponseId: responseIdParam != null
                      ? ResponseId(responseIdParam)
                      : null,
                );
              },
              routes: [
                NamedRoute.response.build(
                  path: 'response/:${ParamId.response_id}',
                  builder: (context, state) => PostPage(
                    postId: PostIdParam.parse(state.pathParameters),
                    focusedResponseId: ResponseId(
                      state.pathParameters[ParamId.response_id.name]!,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        NamedRoute.edit_profile.build(
          path: 'edit_profile',
          builder: (context, state) => AuthRequiredWidget(
            (context) => const EditProfile(),
            action: context.l10n.edit_your_profile,
          ),
        ),
        NamedRoute.profile.build(
          path: 'profile/:${ParamId.user_id}',
          builder: (context, state) => ViewProfilePage(
            UserIdParam.parse(state.pathParameters),
          ),
        ),
        NamedRoute.admin_console.build(
          path: 'admin_console',
          builder: (context, state) => AuthRequiredWidget(
            (context) => const AdminConsolePage(),
            action: 'View Admin Console',
            requireAdmin: true,
          ),
        ),
        NamedRoute.initializing_chat.build(
          path: 'start_chat/:${ParamId.user_id}',
          builder: (ctx, state) => AuthRequiredWidget(
            (context) => StartChatPage(
              user_id: UserIdParam.parse(state.pathParameters),
            ),
            action: ctx.l10n.start_this_chat,
          ),
        ),
        NamedRoute.chats.build(
          path: 'chats',
          builder: (context, state) => AuthRequiredWidget(
            (context) => const Chats(),
            action: context.l10n.view_your_chats,
          ),
          routes: [
            NamedRoute.chat.build(
              path: ':${ParamId.chat_id}',
              builder: (context, state) => AuthRequiredWidget(
                (context) => ChatPage(
                  chat_id: ChatIdParam.parse(state.pathParameters),
                ),
                action: context.l10n.view_this_chat,
              ),
              routes: [
                NamedRoute.chatInfo.build(
                  path: 'info',
                  builder: (context, state) => AuthRequiredWidget(
                    (context) => ChatInfoPage(
                      ChatIdParam.parse(state.pathParameters),
                    ),
                    action: context.l10n.view_this_chat,
                  ),
                ),
              ],
            ),
          ],
        ),
        NamedRoute.emergency.build(
          path: 'emergency',
          builder: (context, state) => AuthRequiredWidget(
            (context) => const EmergencyModuleDashboard(),
            action: context.l10n.support_emergency,
          ),
          routes: [
            NamedRoute.declare_emergency.build(
              path: 'declare',
              builder: (context, state) => const DeclareEmergencyView(),
            ),
          ],
        ),
      ],
    ),
  ],
);
