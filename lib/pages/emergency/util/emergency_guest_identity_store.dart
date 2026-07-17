import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:uuid/uuid.dart';

String? normalizeEmergencyGuestName(String? name) {
  final normalized = name?.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (normalized == null || normalized.isEmpty) return null;
  return normalized;
}

/// True when this guest message belongs to the current invite identity.
///
/// Identity is the invite/display name from the link — not a browser-local id —
/// so reopening the same link on any device/browser still shows history as "You".
bool isEmergencyGuestMessageMine({
  required EmergencyChatMessage message,
  required String? myDisplayName,
  String? guestSenderId,
}) {
  if (message.isSystem) return false;

  final myName = normalizeEmergencyGuestName(myDisplayName);
  if (myName != null &&
      message.senderId.trim().startsWith('guest:') &&
      normalizeEmergencyGuestName(message.senderName) == myName) {
    return true;
  }

  final mineId = guestSenderId?.trim();
  if (mineId != null && mineId.isNotEmpty && message.senderId.trim() == mineId) {
    return true;
  }
  return false;
}

/// Reads the latest guest sender id used in this session for [inviteName].
String? guestIdFromMessageHistory({
  required List<EmergencyChatMessage> messages,
  required String? inviteName,
}) {
  final nameKey = normalizeEmergencyGuestName(inviteName);
  if (nameKey == null) return null;

  for (final message in messages.reversed) {
    if (message.isSystem) continue;
    final senderId = message.senderId.trim();
    if (!senderId.startsWith('guest:')) continue;
    if (normalizeEmergencyGuestName(message.senderName) != nameKey) continue;
    final id = senderId.substring('guest:'.length).trim();
    if (id.isNotEmpty) return id;
  }
  return null;
}

/// Prefer history for this invite name; otherwise create a fresh id for first send.
String resolveEmergencyGuestIdFromHistory({
  required List<EmergencyChatMessage> messages,
  required String? inviteName,
  String? fallbackGuestId,
}) {
  final fromHistory = guestIdFromMessageHistory(
    messages: messages,
    inviteName: inviteName,
  );
  if (fromHistory != null) return fromHistory;

  final fallback = fallbackGuestId?.trim();
  if (fallback != null && fallback.isNotEmpty) return fallback;

  return const Uuid().v4();
}
