import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';

abstract class EmergencyChatRepository {
  /// Creates the group room for the owner and invited emergency contacts.
  Future<void> setupGroupRoom({
    required String sessionId,
    required String ownerId,
    required List<String> contactUserIds,
    required String ownerDisplayName,
    required String incidentType,
    String participantRole = 'emergency_contact',
  });

  Future<void> addContactsToRoom({
    required String sessionId,
    required String ownerId,
    required List<String> contactUserIds,
    required String ownerDisplayName,
    String participantRole = 'emergency_contact',
  });

  /// Registered contact user ids already on this session (for re-notify).
  Future<List<String>> fetchInvitedRegisteredUserIds({
    required String sessionId,
  });

  /// LEGACY (login invite flow): join via Auth0 + `join_emergency_live_chat` RPC.
  /// SMS/email contacts now use guest chat instead.
  @Deprecated('Guest chat replaced login invite flow')
  Future<String?> joinLiveChatSession({required String sessionId});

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
