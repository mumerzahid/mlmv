import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_chat_repository.dart';
import 'package:peer_support_mlmv/util/debug_log_full.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EmergencyChatRepositoryImpl implements EmergencyChatRepository {
  final SupabaseClient? supabaseClient;

  EmergencyChatRepositoryImpl({required this.supabaseClient});

  SupabaseClient? get _client => supabaseClient;

  @override
  Future<void> setupGroupRoom({
    required String sessionId,
    required String ownerId,
    required List<String> supporterUserIds,
    required String ownerDisplayName,
    required String incidentType,
  }) async {
    final client = _client;
    if (client == null) return;

    try {
      final participants = <Map<String, dynamic>>[
        {'emergency_id': sessionId, 'user_id': ownerId, 'role': 'owner'},
        ...supporterUserIds.map(
          (id) => {
            'emergency_id': sessionId,
            'user_id': id,
            'role': 'supporter',
          },
        ),
      ];

      debugLogFull(
        '[EmergencyDeclare API] UPSERT emergency_session_participants',
        participants,
      );
      await client.from('emergency_session_participants').upsert(participants);

      final systemMessageBody =
          '$ownerDisplayName declared an emergency ($incidentType). '
          'This room is open for live coordination.';
      debugLogFull(
        '[EmergencyDeclare API] INSERT emergency_messages (system)',
        {
          'emergency_id': sessionId,
          'sender_id': ownerId,
          'sender_name': 'System',
          'body': systemMessageBody,
          'is_system': true,
        },
      );

      await sendSystemMessage(
        sessionId: sessionId,
        senderId: ownerId,
        body: systemMessageBody,
      );
    } catch (e) {
      debugPrint('Error setting up emergency group room: $e');
    }
  }

  @override
  Future<List<EmergencyChatMessage>> fetchMessages(String sessionId) async {
    final client = _client;
    if (client == null) return [];

    try {
      final response = await client
          .from('emergency_messages')
          .select()
          .eq('emergency_id', sessionId)
          .order('created_at', ascending: true);

      return (response as List<dynamic>)
          .map((row) => EmergencyChatMessage.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching emergency messages: $e');
      return [];
    }
  }

  @override
  Stream<List<EmergencyChatMessage>> watchMessages(String sessionId) {
    final client = _client;
    if (client == null) {
      return Stream.value([]);
    }

    final controller = StreamController<List<EmergencyChatMessage>>();

    Future<void> refresh() async {
      if (!controller.isClosed) {
        controller.add(await fetchMessages(sessionId));
      }
    }

    RealtimeChannel? channel;

    Future<void> start() async {
      await refresh();
      channel = client
          .channel('emergency-chat-$sessionId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'emergency_messages',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'emergency_id',
              value: sessionId,
            ),
            callback: (_) => refresh(),
          )
          .subscribe();
    }

    start();

    controller.onCancel = () async {
      if (channel != null) {
        await client.removeChannel(channel!);
      }
    };

    return controller.stream;
  }

  @override
  Future<bool> sendMessage({
    required String sessionId,
    required String senderId,
    required String senderName,
    required String body,
  }) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('emergency_messages').insert({
        'emergency_id': sessionId,
        'sender_id': senderId,
        'sender_name': senderName,
        'body': body,
        'is_system': false,
      });
      return true;
    } catch (e) {
      debugPrint('Error sending emergency chat message: $e');
      return false;
    }
  }

  @override
  Future<void> sendSystemMessage({
    required String sessionId,
    required String senderId,
    required String body,
  }) async {
    final client = _client;
    if (client == null) return;

    try {
      await client.from('emergency_messages').insert({
        'emergency_id': sessionId,
        'sender_id': senderId,
        'sender_name': 'System',
        'body': body,
        'is_system': true,
      });
    } catch (e) {
      debugPrint('Error sending emergency system message: $e');
    }
  }

  @override
  Future<String?> fetchLiveSessionAsParticipant(String userId) async {
    final client = _client;
    if (client == null) return null;

    try {
      final response = await client
          .from('emergency_session_participants')
          .select('emergency_id, emergency_sessions(id, is_live, user_id)')
          .eq('user_id', userId)
          .eq('role', 'supporter');

      for (final row in response as List<dynamic>) {
        final session = row['emergency_sessions'] as Map<String, dynamic>?;
        if (session == null) continue;
        final isLive = session['is_live'] as bool? ?? false;
        final ownerId = session['user_id'] as String?;
        if (isLive && ownerId != userId) {
          return row['emergency_id'] as String?;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching supporter live session: $e');
      return null;
    }
  }
}
