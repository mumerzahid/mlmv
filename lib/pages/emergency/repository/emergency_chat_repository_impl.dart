import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_chat_repository.dart';
import 'package:peer_support_mlmv/util/debug_log_full.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _inviteParticipantRoles = ['supporter', 'emergency_contact'];

class EmergencyChatRepositoryImpl implements EmergencyChatRepository {
  final SupabaseClient? supabaseClient;

  EmergencyChatRepositoryImpl({required this.supabaseClient});

  SupabaseClient? get _client => supabaseClient;

  @override
  Future<void> setupGroupRoom({
    required String sessionId,
    required String ownerId,
    required List<String> contactUserIds,
    required String ownerDisplayName,
    required String incidentType,
    String participantRole = 'emergency_contact',
  }) async {
    final client = _client;
    if (client == null) return;

    try {
      final participants = <Map<String, dynamic>>[
        {
          'emergency_id': sessionId,
          'user_id': ownerId,
          'role': 'owner',
          'last_seen_at': DateTime.now().toUtc().toIso8601String(),
        },
        ...contactUserIds.map(
          (id) => {
            'emergency_id': sessionId,
            'user_id': id,
            'role': participantRole,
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
  Future<void> addContactsToRoom({
    required String sessionId,
    required String ownerId,
    required List<String> contactUserIds,
    required String ownerDisplayName,
    String participantRole = 'emergency_contact',
  }) async {
    final client = _client;
    if (client == null || contactUserIds.isEmpty) return;

    try {
      final participants = contactUserIds.map(
        (id) => {
          'emergency_id': sessionId,
          'user_id': id,
          'role': participantRole,
        },
      ).toList();

      debugLogFull(
        '[EmergencyDeclare API] ADD emergency_session_participants',
        participants,
      );
      await client.from('emergency_session_participants').upsert(participants);

      final systemMessageBody =
          '$ownerDisplayName added emergency contact(s) to the coordination room.';
      await sendSystemMessage(
        sessionId: sessionId,
        senderId: ownerId,
        body: systemMessageBody,
      );
    } catch (e) {
      debugPrint('Error adding emergency contacts to group room: $e');
    }
  }

  @override
  Future<List<String>> fetchInvitedRegisteredUserIds({
    required String sessionId,
  }) async {
    final client = _client;
    if (client == null) return [];

    try {
      final response = await client
          .from('emergency_session_participants')
          .select('user_id')
          .eq('emergency_id', sessionId)
          .inFilter('role', _inviteParticipantRoles);

      final ids = <String>{};
      for (final row in response as List<dynamic>) {
        final id = (row as Map<String, dynamic>)['user_id'] as String?;
        if (id != null && id.isNotEmpty) ids.add(id);
      }
      return ids.toList();
    } catch (e) {
      debugPrint('Error fetching invited registered user ids: $e');
      return [];
    }
  }

  @override
  @Deprecated('Guest chat replaced login invite flow')
  Future<String?> joinLiveChatSession({required String sessionId}) async {
    // LEGACY (login invite flow):
    // final result = await client.rpc('join_emergency_live_chat', ...);
    debugPrint(
      '[EmergencyJoin] joinLiveChatSession is legacy — use guest chat links',
    );
    return null;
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
          .map((row) =>
              EmergencyChatMessage.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching emergency messages: $e');
      return [];
    }
  }

  static const _messagePollInterval = Duration(seconds: 4);

  @override
  Stream<List<EmergencyChatMessage>> watchMessages(String sessionId) {
    final client = _client;
    if (client == null) {
      return Stream.value([]);
    }

    final controller = StreamController<List<EmergencyChatMessage>>();
    Timer? pollTimer;
    RealtimeChannel? channel;

    Future<void> refresh() async {
      if (controller.isClosed) return;
      try {
        controller.add(await fetchMessages(sessionId));
      } catch (e) {
        debugPrint('[EmergencyChat] refresh failed: $e');
      }
    }

    Future<void> subscribeRealtime() async {
      if (controller.isClosed) return;

      if (channel != null) {
        await client.removeChannel(channel!);
        channel = null;
      }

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
          .subscribe((status, [error]) {
        debugPrint(
          '[EmergencyChat] realtime $sessionId status=$status error=$error',
        );
        if (status == RealtimeSubscribeStatus.channelError ||
            status == RealtimeSubscribeStatus.timedOut) {
          Future.delayed(const Duration(seconds: 2), subscribeRealtime);
        }
      });
    }

    Future<void> start() async {
      await refresh();
      await subscribeRealtime();
      pollTimer = Timer.periodic(_messagePollInterval, (_) => refresh());
    }

    start();

    controller.onCancel = () async {
      pollTimer?.cancel();
      if (channel != null) {
        await client.removeChannel(channel!);
      }
    };

    return controller.stream;
  }

  @override
  Future<List<EmergencyChatParticipant>> fetchParticipants(
    String sessionId,
  ) async {
    final client = _client;
    if (client == null) return [];

    try {
      final response = await client
          .from('emergency_session_participants')
          .select()
          .eq('emergency_id', sessionId);

      return (response as List<dynamic>)
          .map(
            (row) =>
                EmergencyChatParticipant.fromJson(row as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('Error fetching emergency participants: $e');
      return [];
    }
  }

  static const _presencePollInterval = Duration(seconds: 15);

  @override
  Stream<List<EmergencyChatParticipant>> watchParticipants(String sessionId) {
    final client = _client;
    if (client == null) {
      return Stream.value([]);
    }

    final controller = StreamController<List<EmergencyChatParticipant>>();
    Timer? pollTimer;
    RealtimeChannel? channel;

    Future<void> refresh() async {
      if (controller.isClosed) return;
      try {
        controller.add(await fetchParticipants(sessionId));
      } catch (e) {
        debugPrint('[EmergencyChat] participant refresh failed: $e');
      }
    }

    Future<void> subscribeRealtime() async {
      if (controller.isClosed) return;

      if (channel != null) {
        await client.removeChannel(channel!);
        channel = null;
      }

      channel = client
          .channel('emergency-presence-$sessionId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'emergency_session_participants',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'emergency_id',
              value: sessionId,
            ),
            callback: (_) => refresh(),
          )
          .subscribe((status, [error]) {
        debugPrint(
          '[EmergencyChat] presence $sessionId status=$status error=$error',
        );
        if (status == RealtimeSubscribeStatus.channelError ||
            status == RealtimeSubscribeStatus.timedOut) {
          Future.delayed(const Duration(seconds: 2), subscribeRealtime);
        }
      });
    }

    Future<void> start() async {
      await refresh();
      await subscribeRealtime();
      pollTimer = Timer.periodic(_presencePollInterval, (_) => refresh());
    }

    start();

    controller.onCancel = () async {
      pollTimer?.cancel();
      if (channel != null) {
        await client.removeChannel(channel!);
      }
    };

    return controller.stream;
  }

  @override
  Future<void> updatePresence({
    required String sessionId,
    required String userId,
  }) async {
    final client = _client;
    if (client == null) return;

    try {
      final response = await client
          .from('emergency_session_participants')
          .update({'last_seen_at': DateTime.now().toUtc().toIso8601String()})
          .eq('emergency_id', sessionId)
          .eq('user_id', userId)
          .select('user_id');
      if ((response as List).isEmpty) {
        debugPrint(
          '[EmergencyChat] presence update matched no rows '
          '(session=$sessionId user=$userId)',
        );
      }
    } catch (e) {
      debugPrint('Error updating emergency presence: $e');
    }
  }

  @override
  Future<bool> sendMessage({
    required String sessionId,
    required String senderId,
    required String senderName,
    required String body,
    EmergencyChatMessageType messageType = EmergencyChatMessageType.text,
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
        'message_type': messageType.toJson(),
      });
      await updatePresence(sessionId: sessionId, userId: senderId);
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
        'message_type': EmergencyChatMessageType.text.toJson(),
      });
    } catch (e) {
      debugPrint('Error sending emergency system message: $e');
    }
  }

  static const _liveSessionPollInterval = Duration(seconds: 5);

  @override
  Stream<String?> watchLiveSessionAsParticipant(String userId) {
    final client = _client;
    if (client == null) {
      return Stream.value(null);
    }

    final controller = StreamController<String?>();
    Timer? pollTimer;
    RealtimeChannel? channel;

    Future<void> refresh() async {
      if (controller.isClosed) return;
      try {
        controller.add(await fetchLiveSessionAsParticipant(userId));
      } catch (e) {
        debugPrint('[EmergencyChat] live session refresh failed: $e');
      }
    }

    Future<void> subscribeRealtime() async {
      if (controller.isClosed) return;

      if (channel != null) {
        await client.removeChannel(channel!);
        channel = null;
      }

      channel = client
          .channel('emergency-supporter-live-$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'emergency_session_participants',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: userId,
            ),
            callback: (_) => refresh(),
          )
          .subscribe((status, [error]) {
        debugPrint(
          '[EmergencyChat] supporter live $userId status=$status error=$error',
        );
        if (status == RealtimeSubscribeStatus.channelError ||
            status == RealtimeSubscribeStatus.timedOut) {
          Future.delayed(const Duration(seconds: 2), subscribeRealtime);
        }
      });
    }

    Future<void> start() async {
      await refresh();
      await subscribeRealtime();
      pollTimer = Timer.periodic(_liveSessionPollInterval, (_) => refresh());
    }

    start();

    controller.onCancel = () async {
      pollTimer?.cancel();
      if (channel != null) {
        await client.removeChannel(channel!);
      }
    };

    return controller.stream;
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
          .inFilter('role', _inviteParticipantRoles);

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

  @override
  Future<String?> fetchLatestSupporterSession(String userId) async {
    final live = await fetchLiveSessionAsParticipant(userId);
    if (live != null) return live;

    final client = _client;
    if (client == null) return null;

    try {
      final response = await client
          .from('emergency_session_participants')
          .select(
              'emergency_id, joined_at, emergency_sessions(is_live, user_id)')
          .eq('user_id', userId)
          .inFilter('role', _inviteParticipantRoles)
          .order('joined_at', ascending: false)
          .limit(5);

      for (final row in response as List<dynamic>) {
        final session = row['emergency_sessions'] as Map<String, dynamic>?;
        if (session == null) continue;
        final ownerId = session['user_id'] as String?;
        if (ownerId != userId) {
          return row['emergency_id'] as String?;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching latest supporter session: $e');
      return null;
    }
  }
}
