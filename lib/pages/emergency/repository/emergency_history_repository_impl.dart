import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:peer_support_mlmv/pages/emergency/model/history_log_entry.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_history_repository.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class EmergencyHistoryRepositoryImpl implements EmergencyHistoryRepository {
  final SupabaseClient? supabaseClient;
  
  EmergencyHistoryRepositoryImpl({required this.supabaseClient});

  @override
  Future<(String, String, List<HistoryLogEntry>)?> fetchActiveSession(String userId) async {
    final client = supabaseClient;
    if (client == null) return null;

    try {
      // 1. Check for an active session
      final sessionResponse = await client
          .from('emergency_sessions')
          .select()
          .eq('user_id', userId)
          .eq('is_live', true)
          .maybeSingle();

      if (sessionResponse == null) return null;

      final sessionId = sessionResponse['id'] as String;
      final incidentType = sessionResponse['incident_type'] as String;

      // 2. Fetch the logs for this session, ordering by latest first
      final logsResponse = await client
          .from('emergency_logs')
          .select()
          .eq('emergency_id', sessionId)
          .order('created_at', ascending: false);

      final List<HistoryLogEntry> entries = [];
      for (var log in logsResponse as List<dynamic>) {
        final logType = log['log_type'] as String;
        final message = log['message'] as String?;
        final mediaPath = log['media_path'] as String?;
        final createdAt = DateTime.parse(log['created_at'] as String).toLocal();

        MediaItem? item;
        if (mediaPath != null) {
          item = MediaItem(
            id: const Uuid().v4(),
            path: mediaPath, // We will recognize this as remote if it doesn't start with /
            type: MediaType.image,
          );
        }

        entries.add(HistoryLogEntry(
          type: incidentType,
          timestamp: createdAt,
          isMarkedSafe: logType == 'MARKED_SAFE',
          updateMessage: message,
          updateImage: item,
        ));
      }

      return (sessionId, incidentType, entries);
    } catch (e) {
      debugPrint("Error fetching active session: $e");
      return null;
    }
  }

  @override
  Future<String?> startSession(String userId, String incidentType) async {
    final client = supabaseClient;
    if (client == null) return null;

    try {
      // Create session
      final sessionResponse = await client
          .from('emergency_sessions')
          .insert({
            'user_id': userId,
            'incident_type': incidentType,
            'is_live': true,
          })
          .select('id')
          .single();
      
      final sessionId = sessionResponse['id'] as String;

      // Create initial STARTED log
      await client.from('emergency_logs').insert({
        'emergency_id': sessionId,
        'user_id': userId,
        'log_type': 'STARTED',
      });

      return sessionId;
    } catch (e) {
      debugPrint("Error starting session: $e");
      return null;
    }
  }

  @override
  Future<void> addEmergencyUpdate(
    String userId, 
    String sessionId, 
    String logType, 
    {String? message, MediaItem? image}
  ) async {
    final client = supabaseClient;
    if (client == null) return;

    try {
      String? remoteMediaPath;

      // Upload image if present
      if (image != null && image.path.isNotEmpty) {
        final file = File(image.path);
        if (await file.exists()) {
          final ext = image.path.split('.').last;
          final fileName = const Uuid().v4();
          final storagePath = '$userId/$fileName.$ext';

          await client.storage.from('emergency_media').upload(
            storagePath, 
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );
          
          remoteMediaPath = storagePath;
        }
      }

      // Insert log
      await client.from('emergency_logs').insert({
        'emergency_id': sessionId,
        'user_id': userId,
        'log_type': logType,
        'message': message,
        'media_path': remoteMediaPath,
      });

    } catch (e, stacktrace) {
      debugPrint("Error adding emergency update: $e \n $stacktrace");
    }
  }

  @override
  Future<void> markSessionSafe(String userId, String sessionId) async {
    final client = supabaseClient;
    if (client == null) return;

    try {
      // 1. Mark session as no longer live
      await client
          .from('emergency_sessions')
          .update({
            'is_live': false,
            'resolved_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', sessionId);

      // 2. Add MARKED_SAFE log
      await client.from('emergency_logs').insert({
        'emergency_id': sessionId,
        'user_id': userId,
        'log_type': 'MARKED_SAFE',
      });

    } catch (e) {
      debugPrint("Error marking session safe: $e");
    }
  }

  @override
  Future<List<HistoryLogEntry>> fetchAllHistory(String userId) async {
    final client = supabaseClient;
    if (client == null) return [];

    try {
      final response = await client
          .from('emergency_logs')
          .select('*, emergency_sessions(incident_type)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final List<HistoryLogEntry> entries = [];
      for (var log in response as List<dynamic>) {
        final logType = log['log_type'] as String;
        final message = log['message'] as String?;
        final mediaPath = log['media_path'] as String?;
        final createdAt = DateTime.parse(log['created_at'] as String).toLocal();

        // Access the joined incident type
        final session = log['emergency_sessions'] as Map<String, dynamic>?;
        final incidentType = session?['incident_type'] as String? ?? 'Unknown';

        MediaItem? item;
        if (mediaPath != null) {
          item = MediaItem(
            id: const Uuid().v4(),
            path: mediaPath,
            type: MediaType.image,
          );
        }

        entries.add(HistoryLogEntry(
          type: incidentType,
          timestamp: createdAt,
          isMarkedSafe: logType == 'MARKED_SAFE',
          updateMessage: message,
          updateImage: item,
        ));
      }

      return entries;
    } catch (e) {
      debugPrint("Error fetching all history: $e");
      return [];
    }
  }
}
