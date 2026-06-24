enum EmergencyChatMessageType {
  text,
  location;

  static EmergencyChatMessageType fromJson(String? value) {
    return switch (value) {
      'location' => EmergencyChatMessageType.location,
      _ => EmergencyChatMessageType.text,
    };
  }

  String toJson() => name;
}

class EmergencyChatMessage {
  final String id;
  final String emergencyId;
  final String senderId;
  final String senderName;
  final String body;
  final bool isSystem;
  final EmergencyChatMessageType messageType;
  final DateTime createdAt;

  const EmergencyChatMessage({
    required this.id,
    required this.emergencyId,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.isSystem,
    required this.messageType,
    required this.createdAt,
  });

  bool get isLocation => messageType == EmergencyChatMessageType.location;

  factory EmergencyChatMessage.fromJson(Map<String, dynamic> json) {
    return EmergencyChatMessage(
      id: json['id'] as String,
      emergencyId: json['emergency_id'] as String,
      senderId: json['sender_id'] as String,
      senderName: json['sender_name'] as String? ?? '',
      body: json['body'] as String,
      isSystem: json['is_system'] as bool? ?? false,
      messageType: EmergencyChatMessageType.fromJson(
        json['message_type'] as String?,
      ),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}

class EmergencyChatParticipant {
  final String userId;
  final String role;
  final DateTime? lastSeenAt;

  const EmergencyChatParticipant({
    required this.userId,
    required this.role,
    this.lastSeenAt,
  });

  bool get isOnline {
    final seen = lastSeenAt;
    if (seen == null) return false;
    return DateTime.now().difference(seen) < const Duration(minutes: 2);
  }

  factory EmergencyChatParticipant.fromJson(Map<String, dynamic> json) {
    final lastSeenRaw = json['last_seen_at'] as String?;
    return EmergencyChatParticipant(
      userId: json['user_id'] as String,
      role: json['role'] as String? ?? 'supporter',
      lastSeenAt:
          lastSeenRaw != null ? DateTime.parse(lastSeenRaw).toLocal() : null,
    );
  }
}
