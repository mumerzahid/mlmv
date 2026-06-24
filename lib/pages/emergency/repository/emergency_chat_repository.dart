import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';

abstract class EmergencyChatRepository {
  /// Creates the group room for the owner and selected supporters.
  Future<void> setupGroupRoom({
    required String sessionId,
    required String ownerId,
    required List<String> supporterUserIds,
    required String ownerDisplayName,
    required String incidentType,
  });

  Future<void> addSupportersToRoom({
    required String sessionId,
    required String ownerId,
    required List<String> supporterUserIds,
    required String ownerDisplayName,
  });

  Future<List<EmergencyChatMessage>> fetchMessages(String sessionId);

  Stream<List<EmergencyChatMessage>> watchMessages(String sessionId);

  Future<List<EmergencyChatParticipant>> fetchParticipants(String sessionId);

  Stream<List<EmergencyChatParticipant>> watchParticipants(String sessionId);

  Future<void> updatePresence({
    required String sessionId,
    required String userId,
  });

  /// Returns false when the insert fails (e.g. table missing or RLS denied).
  Future<bool> sendMessage({
    required String sessionId,
    required String senderId,
    required String senderName,
    required String body,
    EmergencyChatMessageType messageType = EmergencyChatMessageType.text,
  });

  Future<void> sendSystemMessage({
    required String sessionId,
    required String senderId,
    required String body,
  });

  /// Live session where the current user is a supporter participant (not owner).
  Future<String?> fetchLiveSessionAsParticipant(String userId);

  /// Emits when the user is added to or removed from a live emergency session.
  Stream<String?> watchLiveSessionAsParticipant(String userId);

  /// Most recent emergency session the user participated in as a supporter.
  Future<String?> fetchLatestSupporterSession(String userId);
}
