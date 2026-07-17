import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/api/account.dart';
import 'package:peer_support_mlmv/model/auth.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_contact.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_live_chat_contacts.dart';
import 'package:peer_support_mlmv/pages/emergency/service/emergency_stream_invite_service.dart';
import 'package:peer_support_mlmv/state/chat.dart';

typedef LiveChatInviteResult = ({
  String inviteUrl,
  List<String> registeredUserIds,
});

/// Sets up or extends the live chat room for one emergency session.
///
/// Always reuses [sessionId] — never creates a new emergency/chat session.
/// Guest invite links stay `sessionId` + contact name, so previous members
/// keep the same URL they already received.
Future<LiveChatInviteResult> setupEmergencyContactLiveChat({
  required Ref ref,
  required UserAuth userAuth,
  required String sessionId,
  required String ownerId,
  required String ownerName,
  required String incidentType,
  required List<EmergencyContact> contacts,
  required bool isNewRoom,
}) async {
  final inviteUrl = liveChatInviteWebUrl(sessionId);

  if (contacts.isEmpty) {
    return (
      inviteUrl: inviteUrl,
      registeredUserIds: <String>[],
    );
  }

  final chatRepo = ref.read(emergencyChatRepositoryProvider);
  final registeredUserIds = <String>[];

  debugPrint(
    '[LiveChatInvite] ${isNewRoom ? 'Creating' : 'Extending'} live chat '
    'for session $sessionId (${contacts.length} contact(s); '
    'previous members keep their existing invite links)',
  );

  for (final contact in contacts) {
    final email = normalizeContactEmail(contact.email);
    if (email.isEmpty) {
      debugPrint(
        '[LiveChatInvite] Contact "${contact.name}": no email for lookup '
        '(phone: ${contact.phone}); will receive personalized link via SMS/email',
      );
      continue;
    }

    final userId = await AccountApi.lookupUserIdByEmail(
      userAuth: userAuth,
      email: email,
    );
    if (userId != null && userId != ownerId) {
      registeredUserIds.add(userId);
      debugPrint(
        '[LiveChatInvite] "${contact.name}" is a registered app user — '
        'will receive in-app push AND personalized invite link in SMS/email',
      );
    }
  }

  // On updates, only notify/add the contacts passed in (new members).
  // Do not re-invite people who already have a working session link.
  final previouslyInvited = isNewRoom
      ? const <String>[]
      : await chatRepo.fetchInvitedRegisteredUserIds(sessionId: sessionId);
  final previouslyInvitedSet = previouslyInvited.toSet();
  final notifyUserIds = registeredUserIds
      .where((id) => id != ownerId && !previouslyInvitedSet.contains(id))
      .toSet()
      .toList();

  if (isNewRoom) {
    await chatRepo.setupGroupRoom(
      sessionId: sessionId,
      ownerId: ownerId,
      contactUserIds: registeredUserIds.toSet().toList(),
      ownerDisplayName: ownerName,
      incidentType: incidentType,
    );
  } else if (notifyUserIds.isNotEmpty) {
    await chatRepo.addContactsToRoom(
      sessionId: sessionId,
      ownerId: ownerId,
      contactUserIds: notifyUserIds,
      ownerDisplayName: ownerName,
    );
  }

  if (notifyUserIds.isNotEmpty || (isNewRoom && registeredUserIds.isNotEmpty)) {
    final streamTargets =
        isNewRoom ? registeredUserIds.toSet().toList() : notifyUserIds;
    try {
      final streamClient = await ref.read(streamClientProvider.future);
      await sendEmergencyLiveChatInviteViaStream(
        client: streamClient,
        sessionId: sessionId,
        ownerId: ownerId,
        supporterUserIds: streamTargets,
        ownerName: ownerName,
        incidentType: incidentType,
      );
    } catch (e, stack) {
      debugPrint('Stream live chat invite failed: $e');
      debugPrint('$stack');
    }
  }

  debugPrint(
    '[LiveChatInvite] Session $sessionId invite base URL:\n  $inviteUrl',
  );

  return (
    inviteUrl: inviteUrl,
    registeredUserIds: isNewRoom
        ? registeredUserIds.toSet().toList()
        : notifyUserIds,
  );
}
