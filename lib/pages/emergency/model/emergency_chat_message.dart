class EmergencyChatMessage {
  final String id;
  final String emergencyId;
  final String senderId;
  final String senderName;
  final String body;
  final bool isSystem;
  final DateTime createdAt;

  const EmergencyChatMessage({
    required this.id,
    required this.emergencyId,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.isSystem,
    required this.createdAt,
  });

  factory EmergencyChatMessage.fromJson(Map<String, dynamic> json) {
    return EmergencyChatMessage(
      id: json['id'] as String,
      emergencyId: json['emergency_id'] as String,
      senderId: json['sender_id'] as String,
      senderName: json['sender_name'] as String? ?? '',
      body: json['body'] as String,
      isSystem: json['is_system'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}
