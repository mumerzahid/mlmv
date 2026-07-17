// LEGACY — login invite flow (Option A). Replaced by guest chat at
// `/emergency/guest?invite=...` (no Auth0). This page is no longer routed.
//
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:go_router/go_router.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:peer_support_mlmv/pages/auth/QuickAuthWidget.dart';
// import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
// import 'package:peer_support_mlmv/pages/emergency/providers/emergency_dashboard_provider.dart';
// import 'package:peer_support_mlmv/pages/emergency/util/emergency_invite_token_storage.dart';
// import 'package:peer_support_mlmv/pages/emergency/service/emergency_invite_session_sync.dart';
// import 'package:peer_support_mlmv/state/auth.dart';
// import 'package:peer_support_mlmv/state/supabase_client.dart';
//
// /// Opens shared emergency live chat via `/emergency/join?session=<id>`.
// /// Signup/login uses the normal Auth0 flow (regular users).
// class EmergencyJoinPage extends HookConsumerWidget { ... }

import 'package:flutter/material.dart';

@Deprecated('Use EmergencyGuestChatPage via /emergency/guest?invite=...')
class EmergencyJoinPage extends StatelessWidget {
  const EmergencyJoinPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'This invite flow is no longer used.\n'
          'Open the live chat link from your SMS or email again.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
