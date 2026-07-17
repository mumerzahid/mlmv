import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_dashboard_provider.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';
import 'package:peer_support_mlmv/util/router.dart';

/// After login, attach registered supporters to an active live chat session
/// (in-app push / notification open). Guest SMS/email links do not use this.
Future<void> syncEmergencyInviteContactOnLogin(
  WidgetRef ref, {
  String? sessionIdHint,
  bool navigateIfRestricted = true,
}) async {
  final userId = await ref.read(currentUserIdProvider.future);
  if (userId == null) return;

  await ref.read(supabaseClientProvider.future);
  final chatRepo = ref.read(emergencyChatRepositoryProvider);

  var liveSessionId = sessionIdHint;
  liveSessionId ??=
      await chatRepo.fetchLiveSessionAsParticipant(userId.value);

  if (liveSessionId != null && liveSessionId.isNotEmpty) {
    ref.read(joinedEmergencyChatSessionProvider.notifier).state = liveSessionId;
    ref.invalidate(supporterLiveEmergencySessionProvider);
    ref.invalidate(supporterEmergencyChatSessionProvider);
    debugPrint(
      '[EmergencyInviteSync] Active live session for ${userId.value}: '
      '$liveSessionId',
    );
  } else {
    ref.read(joinedEmergencyChatSessionProvider.notifier).state = null;
  }

  // LEGACY (login invite flow): restricted nav for emergency_contact_only users.
  // if (navigateIfRestricted && restricted && liveSessionId != null) {
  //   ref.read(emergencyTabIndexProvider.notifier).state = 2;
  //   router.goTyped(NamedRoute.emergency);
  // }

  if (navigateIfRestricted &&
      liveSessionId != null &&
      liveSessionId.isNotEmpty) {
    ref.read(emergencyTabIndexProvider.notifier).state = 2;
    router.goTyped(NamedRoute.emergency);
  }
}

/// Parses local notification payload from [emergencyChatInvitePayload].
String? sessionIdFromEmergencyChatInvitePayload(String payload) {
  const prefix = 'emergency_chat:';
  if (!payload.startsWith(prefix)) return null;
  final sessionId = payload.substring(prefix.length).trim();
  return sessionId.isEmpty ? null : sessionId;
}
