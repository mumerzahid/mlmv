import 'package:peer_support_mlmv/model/chat.dart';

/// Stream push payloads may use `messaging:emergency-<sessionId>` or
/// `messaging:chat-<id>` instead of the bare channel id.
String normalizeNotificationChannelId(String channelId) {
  if (channelId.contains(':')) {
    return channelId.split(':').last;
  }
  return channelId;
}

bool isEmergencyNotificationChannelId(String? channelId) {
  if (channelId == null || channelId.isEmpty) return false;
  return normalizeNotificationChannelId(channelId)
      .startsWith('emergency-');
}

bool isEmergencyNotificationData(Map<String, String> data) {
  if (data['type'] == 'emergency_chat') return true;
  return isEmergencyNotificationChannelId(data['channel_id']);
}

ChatId? tryChatIdFromNotificationChannelId(String? channelId) {
  if (channelId == null || channelId.isEmpty) return null;

  final normalized = normalizeNotificationChannelId(channelId);
  if (!normalized.startsWith('chat-')) return null;

  final idPart = normalized.substring('chat-'.length);
  final id = int.tryParse(idPart);
  if (id == null) return null;
  return ChatId(id);
}

ChatId chatIdFromChannelId(String channelId) {
  final chatId = tryChatIdFromNotificationChannelId(channelId);
  if (chatId == null) {
    throw FormatException('Not a supporter chat channel id: $channelId');
  }
  return chatId;
}

String? emergencySessionIdFromNotificationData(Map<String, String> data) {
  final sessionId = data['session_id'];
  if (sessionId != null && sessionId.isNotEmpty) return sessionId;

  final channelId = data['channel_id'];
  if (channelId == null || channelId.isEmpty) return null;

  final normalized = normalizeNotificationChannelId(channelId);
  if (!normalized.startsWith('emergency-')) return null;
  return normalized.substring('emergency-'.length);
}
