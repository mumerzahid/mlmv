import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/model/history_log_entry.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_file_upload.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_history_repository.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_live_chat_contacts.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:peer_support_mlmv/util/debug_log_full.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class EmergencyHistoryRepositoryImpl implements EmergencyHistoryRepository {
  final SupabaseClient? supabaseClient;
  
  EmergencyHistoryRepositoryImpl({required this.supabaseClient});

  @override
  Future<ActiveEmergencySession?> fetchActiveSession(String userId) async {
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
      final sendSms = sessionResponse['send_sms'] as bool? ?? true;
      final sendEmail = sessionResponse['send_email'] as bool? ?? true;
      final whoAreYouWith =
          sessionResponse['who_are_you_with'] as String? ?? '';
      final currentSituation =
          sessionResponse['current_situation'] as String? ?? '';
      final currentLocationAddress =
          sessionResponse['current_location_address'] as String? ?? '';
      final temporaryContacts =
          _parseTemporaryContacts(sessionResponse['temporary_contacts']);
      final isTrackingEnabled =
          sessionResponse['is_tracking_enabled'] as bool? ?? false;
      final trackingDuration =
          sessionResponse['tracking_duration'] as String? ?? '1m';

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

      final sessionPhotos = _attachmentMediaFromLogs(logsResponse);

      return (
        sessionId: sessionId,
        incidentType: incidentType,
        sendSms: sendSms,
        sendEmail: sendEmail,
        whoAreYouWith: whoAreYouWith,
        currentSituation: currentSituation,
        currentLocationAddress: currentLocationAddress,
        temporaryContacts: temporaryContacts,
        sessionPhotos: sessionPhotos,
        isTrackingEnabled: isTrackingEnabled,
        trackingDuration: trackingDuration,
        historyEntries: entries,
      );
    } catch (e) {
      debugPrint("Error fetching active session: $e");
      return null;
    }
  }

  @override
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
  }) async {
    final client = supabaseClient;
    if (client == null) return null;

    try {
      final payload = {
        'user_id': userId,
        'incident_type': incidentType,
        'is_live': true,
        'owner_display_name': ownerDisplayName,
        'live_chat_invited_contacts': liveChatInvitedContacts
            .map(
              (contact) => {
                'name': contact['name'] ?? '',
                'kind': contact['kind'] ?? 'plan',
              },
            )
            .toList(),
        ..._sessionDetailsPayload(
          sendSms: sendSms,
          sendEmail: sendEmail,
          whoAreYouWith: whoAreYouWith,
          currentSituation: currentSituation,
          currentLocationAddress: currentLocationAddress,
          temporaryContacts: temporaryContacts,
          isTrackingEnabled: isTrackingEnabled,
          trackingDuration: trackingDuration,
        ),
      };
      debugLogFull(
        '[EmergencyDeclare API] INSERT emergency_sessions',
        payload,
      );

      // Create session
      final sessionResponse = await client
          .from('emergency_sessions')
          .insert(payload)
          .select('id')
          .single();
      
      final sessionId = sessionResponse['id'] as String;
      debugLogFull(
        '[EmergencyDeclare API] INSERT emergency_sessions response',
        sessionResponse,
      );

      return sessionId;
    } catch (e) {
      debugPrint("Error starting session: $e");
      return null;
    }
  }

  @override
  Future<String?> addEmergencyUpdate(
    String userId, 
    String sessionId, 
    String logType, 
    {String? message, MediaItem? image}
  ) async {
    final client = supabaseClient;
    if (client == null) return null;

    try {
      String? remoteMediaPath;
      String? publicUrl;

      // Upload image if present
      if (image != null) {
        final ext = _imageExtension(image);
        if (ext != null) {
          final fileName = const Uuid().v4();
          final storagePath = '$userId/$fileName.$ext';

          if (image.bytes != null && image.bytes!.isNotEmpty) {
            await client.storage.from('emergency_media').uploadBinary(
                  storagePath,
                  image.bytes!,
                  fileOptions: const FileOptions(
                    cacheControl: '3600',
                    upsert: false,
                  ),
                );
          } else if (image.path.isNotEmpty) {
            await uploadLocalEmergencyFile(
              client.storage.from('emergency_media'),
              storagePath,
              image.path,
            );
          }

          if (image.bytes != null || image.path.isNotEmpty) {
            remoteMediaPath = storagePath;
            publicUrl = client.storage
                .from('emergency_media')
                .getPublicUrl(storagePath);
          }
        }
      }

      // Insert log
      final logPayload = {
        'emergency_id': sessionId,
        'user_id': userId,
        'log_type': logType,
        'message': message,
        'media_path': remoteMediaPath,
      };
      if (image != null) {
        debugLogFull(
          '[EmergencyDeclare API] INSERT emergency_logs (with media metadata)',
          {
            ...logPayload,
            '_media': {
              'id': image.id,
              'name': image.name,
              'path': image.path,
              'type': image.type.name,
              'bytesLength': image.bytes?.length,
            },
          },
        );
      } else {
        debugLogFull(
          '[EmergencyDeclare API] INSERT emergency_logs',
          logPayload,
        );
      }

      await client.from('emergency_logs').insert(logPayload);

      return publicUrl;
    } catch (e, stacktrace) {
      debugPrint("Error adding emergency update: $e \n $stacktrace");
      return null;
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

  String? _imageExtension(MediaItem image) {
    final fromName = image.name?.split('.').last;
    if (fromName != null && fromName.isNotEmpty && fromName != image.name) {
      return fromName.toLowerCase();
    }

    final fromPath = image.path.split('.').last;
    if (fromPath.isNotEmpty && fromPath != image.path) {
      return fromPath.toLowerCase();
    }

    return 'jpg';
  }

  @override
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
  }) async {
    final client = supabaseClient;
    if (client == null) return;

    try {
      final payload = _sessionDetailsPayload(
        sendSms: sendSms,
        sendEmail: sendEmail,
        whoAreYouWith: whoAreYouWith,
        currentSituation: currentSituation,
        currentLocationAddress: currentLocationAddress,
        temporaryContacts: temporaryContacts,
        isTrackingEnabled: isTrackingEnabled,
        trackingDuration: trackingDuration,
      );
      if (liveChatInvitedContacts != null) {
        payload['live_chat_invited_contacts'] = liveChatInvitedContacts
            .map(
              (contact) => {
                'name': contact['name'] ?? '',
                'kind': contact['kind'] ?? 'plan',
              },
            )
            .toList();
      }
      debugLogFull(
        '[EmergencyDeclare API] UPDATE emergency_sessions (id=$sessionId)',
        payload,
      );

      await client.from('emergency_sessions').update(payload).eq('id', sessionId);
    } catch (e) {
      debugPrint('Error updating active session details: $e');
    }
  }

  @override
  Future<void> updateOwnerDisplayName(
    String sessionId,
    String ownerDisplayName,
  ) async {
    final client = supabaseClient;
    if (client == null) return;

    final name = ownerDisplayName.trim();
    if (name.isEmpty) return;

    try {
      await client
          .from('emergency_sessions')
          .update({'owner_display_name': name})
          .eq('id', sessionId);
    } catch (e) {
      debugPrint('Error updating owner display name: $e');
    }
  }

  @override
  Future<List<Map<String, String>>> fetchLiveChatInvitedContacts(
    String sessionId,
  ) async {
    final client = supabaseClient;
    if (client == null) return const [];

    try {
      final row = await client
          .from('emergency_sessions')
          .select('live_chat_invited_contacts')
          .eq('id', sessionId)
          .maybeSingle();
      if (row == null) return const [];
      return _parseLiveChatInvitedContacts(row['live_chat_invited_contacts']);
    } catch (e) {
      debugPrint('Error fetching live chat invited contacts: $e');
      return const [];
    }
  }

  @override
  Future<List<EmergencyAlertReceipt>> fetchAlertReceipts(
    String sessionId,
  ) async {
    final client = supabaseClient;
    if (client == null) return const [];

    try {
      final row = await client
          .from('emergency_sessions')
          .select('alert_notified_contacts')
          .eq('id', sessionId)
          .maybeSingle();
      if (row == null) return const [];
      return _parseAlertReceipts(row['alert_notified_contacts']);
    } catch (e) {
      debugPrint('Error fetching alert receipts: $e');
      return const [];
    }
  }

  @override
  Future<bool> fetchSessionTrackingEnabled(String sessionId) async {
    final client = supabaseClient;
    if (client == null) return false;

    try {
      final row = await client
          .from('emergency_sessions')
          .select('is_tracking_enabled')
          .eq('id', sessionId)
          .maybeSingle();
      return row?['is_tracking_enabled'] as bool? ?? false;
    } catch (e) {
      debugPrint('Error fetching session tracking flag: $e');
      return false;
    }
  }

  @override
  Future<EmergencyAlertDispatch> prepareEmergencyAlertDispatch({
    required String sessionId,
    required List<EmergencyContact> alertContacts,
    required List<EmergencyContact> liveChatContacts,
    required bool liveChatEnabled,
    required bool liveLocationEnabled,
    bool previousLiveLocationEnabled = false,
  }) async {
    final client = supabaseClient;
    if (client == null) {
      return const EmergencyAlertDispatch(recipientPlans: []);
    }

    final previous = await fetchAlertReceipts(sessionId);
    final dispatch = planEmergencyAlertDispatch(
      alertContacts: alertContacts,
      previousReceipts: previous,
      liveChatContacts: liveChatContacts,
      liveChatEnabled: liveChatEnabled,
      liveLocationEnabled: liveLocationEnabled,
      previousLiveLocationEnabled: previousLiveLocationEnabled,
    );

    debugPrint(
      '[AlertDedupe] session=$sessionId '
      'previousReceipts=${previous.length} '
      'recipients=${dispatch.recipientPlans.length} '
      'chatLinks=${dispatch.liveChatRecipients.length} '
      'tracking=${dispatch.showTrackingUrl} '
      'prevTracking=$previousLiveLocationEnabled '
      'nowTracking=$liveLocationEnabled',
    );

    if (dispatch.isEmpty) return dispatch;

    return dispatch;
  }

  @override
  Future<void> persistAlertReceiptsAfterDispatch({
    required String sessionId,
    required EmergencyAlertDispatch dispatch,
    required bool liveLocationEnabled,
  }) async {
    final client = supabaseClient;
    if (client == null || dispatch.isEmpty) return;

    final previous = await fetchAlertReceipts(sessionId);
    final merged = mergeAlertReceiptsAfterDispatch(
      previousReceipts: previous,
      dispatch: dispatch,
      liveLocationEnabled: liveLocationEnabled,
    );

    try {
      final updated = await client
          .from('emergency_sessions')
          .update({
            'alert_notified_contacts':
                merged.map((receipt) => receipt.toJson()).toList(),
          })
          .eq('id', sessionId)
          .select('alert_notified_contacts')
          .maybeSingle();

      if (updated == null) {
        debugPrint(
          '[AlertDedupe] FAILED to persist alert receipts for '
          '$sessionId (no row returned). Check migration + RLS.',
        );
      } else {
        debugPrint(
          '[AlertDedupe] Persisted ${_parseAlertReceipts(updated['alert_notified_contacts']).length} receipt(s)',
        );
      }
    } catch (e) {
      debugPrint(
        '[AlertDedupe] Error persisting alert receipts: $e. '
        'Run migration 20250728120000 if the column is missing.',
      );
    }
  }

  @override
  Future<List<MediaItem>> fetchSessionAttachmentMedia(String sessionId) async {
    final client = supabaseClient;
    if (client == null) return [];

    try {
      final logsResponse = await client
          .from('emergency_logs')
          .select()
          .eq('emergency_id', sessionId)
          .eq('log_type', 'ATTACHMENT')
          .order('created_at', ascending: true);

      return _attachmentMediaFromLogs(logsResponse);
    } catch (e) {
      debugPrint('Error fetching session attachment media: $e');
      return [];
    }
  }
}

Map<String, dynamic> _sessionDetailsPayload({
  required bool sendSms,
  required bool sendEmail,
  required String whoAreYouWith,
  required String currentSituation,
  required String currentLocationAddress,
  required List<EmergencyContact> temporaryContacts,
  required bool isTrackingEnabled,
  required String trackingDuration,
}) {
  return {
    'send_sms': sendSms,
    'send_email': sendEmail,
    'who_are_you_with': whoAreYouWith,
    'current_situation': currentSituation,
    'current_location_address': currentLocationAddress,
    'temporary_contacts':
        temporaryContacts.map((contact) => contact.toJson()).toList(),
    'is_tracking_enabled': isTrackingEnabled,
    'tracking_duration': trackingDuration,
  };
}

List<MediaItem> _attachmentMediaFromLogs(dynamic logsResponse) {
  if (logsResponse is! List) return [];

  final seenPaths = <String>{};
  final photos = <MediaItem>[];

  for (final log in logsResponse) {
    if (log is! Map) continue;
    final mediaPath = log['media_path'] as String?;
    if (mediaPath == null || !seenPaths.add(mediaPath)) continue;

    photos.add(
      MediaItem(
        id: mediaPath,
        path: mediaPath,
        type: MediaType.image,
      ),
    );
  }

  return photos;
}

List<EmergencyContact> _parseTemporaryContacts(dynamic raw) {
  if (raw is! List) return [];

  return raw
      .whereType<Map>()
      .map((contact) => EmergencyContact.fromJson(contact.cast<String, dynamic>()))
      .toList();
}

List<EmergencyAlertReceipt> _parseAlertReceipts(dynamic raw) {
  if (raw is! List) return const [];

  final result = <EmergencyAlertReceipt>[];
  for (final item in raw) {
    if (item is! Map) continue;
    try {
      result.add(
        EmergencyAlertReceipt.fromJson(item.cast<String, dynamic>()),
      );
    } catch (e) {
      debugPrint('Error parsing alert receipt: $e');
    }
  }
  return result;
}

List<Map<String, String>> _parseLiveChatInvitedContacts(dynamic raw) {
  if (raw is! List) return const [];

  final result = <Map<String, String>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final name = item['name']?.toString().trim() ?? '';
    if (name.isEmpty) continue;
    result.add({
      'name': name,
      'kind': item['kind']?.toString().trim().isNotEmpty == true
          ? item['kind'].toString().trim()
          : 'plan',
    });
  }
  return result;
}
