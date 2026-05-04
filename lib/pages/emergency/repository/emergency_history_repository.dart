import 'package:peer_support_mlmv/pages/emergency/model/history_log_entry.dart';
import 'package:peer_support_mlmv/state/media_service.dart';

abstract class EmergencyHistoryRepository {
  /// Fetches the currently live emergency session for the user, if one exists.
  /// Returns a tuple of (sessionId, incidentType, historyEntries) or null if no live session exists.
  Future<(String, String, List<HistoryLogEntry>)?> fetchActiveSession(String userId);

  /// Starts a new emergency session and logs the first "STARTED" entry.
  /// Returns the newly created session id.
  Future<String?> startSession(String userId, String incidentType);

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
}
