import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/model/history_log_entry.dart';
import 'package:peer_support_mlmv/state/media_service.dart';

typedef ActiveEmergencySession = ({
  String sessionId,
  String incidentType,
  bool sendSms,
  bool sendEmail,
  String whoAreYouWith,
  String currentSituation,
  String currentLocationAddress,
  List<EmergencyContact> temporaryContacts,
  List<MediaItem> sessionPhotos,
  bool isTrackingEnabled,
  String trackingDuration,
  List<HistoryLogEntry> historyEntries,
});
abstract class EmergencyHistoryRepository {
  /// Fetches the currently live emergency session for the user, if one exists.
  Future<ActiveEmergencySession?> fetchActiveSession(String userId);

  /// Starts a new emergency session and logs the first "STARTED" entry.
  /// Returns the newly created session id.
  Future<String?> startSession(
    String userId,
    String incidentType, {
    required bool sendSms,
    required bool sendEmail,
    required String whoAreYouWith,
    required String currentSituation,
    required String currentLocationAddress,
    required List<EmergencyContact> temporaryContacts,
    required bool isTrackingEnabled,
    required String trackingDuration,
    String ownerDisplayName = '',
    List<Map<String, String>> liveChatInvitedContacts = const [],
  });

  /// Adds a new update to an existing session.
  /// Handles uploading media if present.
  /// Returns the public URL of the uploaded image if successful.
  Future<String?> addEmergencyUpdate(
    String userId, 
    String sessionId, 
    String logType, 
    {String? message, MediaItem? image}
  );

  /// Marks a specific session as no longer live and logs a "RESOLVED" entry.
  Future<void> markSessionSafe(String userId, String sessionId);

  /// Fetches the complete history of all logs across all sessions for the user.
  Future<List<HistoryLogEntry>> fetchAllHistory(String userId);

  /// Updates alert preferences and declare-form fields for an active session.
  Future<void> updateActiveSessionDetails(
    String sessionId, {
    required bool sendSms,
    required bool sendEmail,
    required String whoAreYouWith,
    required String currentSituation,
    required String currentLocationAddress,
    required List<EmergencyContact> temporaryContacts,
    required bool isTrackingEnabled,
    required String trackingDuration,
    List<Map<String, String>>? liveChatInvitedContacts,
  });

  /// Updates the declarer display name shown to guest live chat clients.
  Future<void> updateOwnerDisplayName(
    String sessionId,
    String ownerDisplayName,
  );

  /// Names already invited to this session's live chat (for update diffs).
  Future<List<Map<String, String>>> fetchLiveChatInvitedContacts(
    String sessionId,
  );

  /// Photos uploaded for this session (ATTACHMENT logs).
  Future<List<MediaItem>> fetchSessionAttachmentMedia(String sessionId);
}
