import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';

abstract class EmergencyChatRepository {
  /// Creates the group room: owner + supporter app users from existing chats.
  Future<void> setupGroupRoom({
    required String sessionId,
    required String ownerId,
    required List<String> supporterUserIds,
    required String ownerDisplayName,
    required String incidentType,
  });

  Future<List<EmergencyChatMessage>> fetchMessages(String sessionId);

  Stream<List<EmergencyChatMessage>> watchMessages(String sessionId);

  /// Returns false when the insert fails (e.g. table missing or RLS denied).
  Future<bool> sendMessage({
    required String sessionId,
    required String senderId,
    required String senderName,
    required String body,
  });

  Future<void> sendSystemMessage({
    required String sessionId,
    required String senderId,
    required String body,
  });

  /// Live session where the current user is a supporter participant (not owner).
  Future<String?> fetchLiveSessionAsParticipant(String userId);
}
