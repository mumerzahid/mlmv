import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GuestInvitedContact {
  const GuestInvitedContact({
    required this.name,
    required this.kind,
  });

  final String name;
  final String kind;

  factory GuestInvitedContact.fromJson(Map<String, dynamic> json) {
    return GuestInvitedContact(
      name: json['name']?.toString().trim() ?? '',
      kind: json['kind']?.toString().trim() ?? 'plan',
    );
  }
}

/// Deduplicate invited contacts by name (case-insensitive).
List<GuestInvitedContact> dedupeGuestInvitedContacts(
  List<GuestInvitedContact> contacts,
) {
  final seen = <String>{};
  final result = <GuestInvitedContact>[];
  for (final contact in contacts) {
    final name = contact.name.trim();
    if (name.isEmpty) continue;
    final key = name.toLowerCase();
    if (seen.add(key)) {
      result.add(GuestInvitedContact(name: name, kind: contact.kind));
    }
  }
  return result;
}

class EmergencyGuestChatInfo {
  const EmergencyGuestChatInfo({
    required this.ok,
    this.sessionId,
    this.incidentType,
    this.ownerName,
    this.ownerUserId,
    this.invitedContacts = const [],
    this.error,
  });

  final bool ok;
  final String? sessionId;
  final String? incidentType;
  final String? ownerName;
  final String? ownerUserId;
  final List<GuestInvitedContact> invitedContacts;
  final String? error;

  factory EmergencyGuestChatInfo.fromJson(Map<String, dynamic> json) {
    final rawContacts = json['invited_contacts'];
    final contacts = <GuestInvitedContact>[];
    if (rawContacts is List) {
      for (final item in rawContacts) {
        final map = item is Map<String, dynamic>
            ? item
            : item is Map
                ? item.map((k, v) => MapEntry(k.toString(), v))
                : null;
        if (map == null) continue;
        final contact = GuestInvitedContact.fromJson(map);
        if (contact.name.isNotEmpty) contacts.add(contact);
      }
    }

    return EmergencyGuestChatInfo(
      ok: json['ok'] == true,
      sessionId: json['session_id']?.toString(),
      incidentType: json['incident_type']?.toString(),
      ownerName: json['owner_name']?.toString().trim(),
      ownerUserId: json['owner_user_id']?.toString().trim(),
      invitedContacts: dedupeGuestInvitedContacts(contacts),
      error: json['error']?.toString(),
    );
  }
}

class EmergencyGuestChatRepository {
  EmergencyGuestChatRepository(this._client);

  final SupabaseClient _client;

  Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    if (value is String) {
      try {
        final decoded = jsonDecode(value);
        return _asStringKeyedMap(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  String _friendlyRpcError(Object e) {
    final text = e.toString();
    if (text.contains('Could not find the function') ||
        text.contains('PGRST202') ||
        text.contains('guest_emergency_chat_info')) {
      return 'guest_rpc_missing';
    }
    if (text.contains('not_live') || text.contains('no longer live')) {
      return 'not_live';
    }
    return text;
  }

  Future<EmergencyGuestChatInfo> fetchChatInfo(String sessionId) async {
    try {
      final result = await _client.rpc<dynamic>(
        'guest_emergency_chat_info',
        params: {'target_session_id': sessionId},
      );
      final map = _asStringKeyedMap(result);
      if (map != null) {
        return EmergencyGuestChatInfo.fromJson(map);
      }
      debugPrint('[GuestChat] Unexpected info response: $result');
      return const EmergencyGuestChatInfo(ok: false, error: 'invalid_response');
    } catch (e) {
      debugPrint('[GuestChat] fetchChatInfo failed: $e');
      return EmergencyGuestChatInfo(ok: false, error: _friendlyRpcError(e));
    }
  }

  Future<List<EmergencyChatMessage>> fetchMessages(String sessionId) async {
    try {
      final result = await _client.rpc<dynamic>(
        'guest_list_emergency_messages',
        params: {'target_session_id': sessionId},
      );
      if (result is! List) return [];
      return result
          .map(_asStringKeyedMap)
          .whereType<Map<String, dynamic>>()
          .map(EmergencyChatMessage.fromJson)
          .toList();
    } catch (e) {
      debugPrint('[GuestChat] fetchMessages failed: $e');
      return [];
    }
  }

  Future<EmergencyChatMessage?> sendMessage({
    required String sessionId,
    required String guestId,
    required String displayName,
    required String body,
    EmergencyChatMessageType messageType = EmergencyChatMessageType.text,
  }) async {
    try {
      final result = await _client.rpc<dynamic>(
        'guest_send_emergency_message',
        params: {
          'target_session_id': sessionId,
          'guest_id': guestId,
          'display_name': displayName,
          'message_body': body,
          'message_type': messageType.toJson(),
        },
      );
      final map = _asStringKeyedMap(result);
      if (map != null) {
        return EmergencyChatMessage.fromJson(map);
      }
      return null;
    } catch (e) {
      debugPrint('[GuestChat] sendMessage failed: $e');
      return null;
    }
  }
}
