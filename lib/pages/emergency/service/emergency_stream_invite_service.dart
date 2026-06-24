import 'package:flutter/foundation.dart';
import 'package:peer_support_mlmv/util/notification_routing.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

const emergencyInviteChannelIdPrefix = 'emergency-';

String emergencyInviteChannelId(String sessionId) =>
    '$emergencyInviteChannelIdPrefix$sessionId';

bool isEmergencyInviteStreamChannelId(String channelId) =>
    isEmergencyNotificationChannelId(channelId);

/// Sends a one-time live chat invite push to selected supporters via Stream.
/// Ongoing emergency chat stays in Supabase; this channel is invite-only.
Future<void> sendEmergencyLiveChatInviteViaStream({
  required StreamChatClient client,
  required String sessionId,
  required String ownerId,
  required List<String> supporterUserIds,
  required String ownerName,
  required String incidentType,
}) async {
  if (supporterUserIds.isEmpty) return;

  final inviteText = '$ownerName declared an emergency ($incidentType). '
      'Tap to join the live chat.';

  try {
    for (final supporterUserId in supporterUserIds) {
      // Use a unique channel ID per supporter to avoid Stream UpdateChannelMembers permission issue (403).
      // We truncate the UUIDs to avoid exceeding GetStream's 64-character channel ID limit.
      final shortSessionId = sessionId.split('-').first;
      final shortSupporterId = supporterUserId.split('-').first;
      final uniqueChannelId = 'emergency-$shortSessionId-$shortSupporterId';

      final channel = client.channel(
        'messaging',
        id: uniqueChannelId,
        extraData: {
          'members': [ownerId, supporterUserId],
          'emergency_session_id': sessionId,
        },
      );

      await channel.watch();

      await channel.sendMessage(
        Message(
          text: inviteText,
          extraData: {
            'emergency_invite': true,
            'session_id': sessionId,
          },
        ),
      );

      debugPrint(
        'Emergency live chat invite sent via Stream to '
        'supporter $supporterUserId for session $sessionId via channel $uniqueChannelId',
      );
    }
  } catch (e, stack) {
    debugPrint('Failed to send emergency live chat invite via Stream: $e');
    debugPrint('$stack');
  }
}
