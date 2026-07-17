import 'package:peer_support_mlmv/pages/emergency/model/emergency_contact.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/util/app_web_origin.dart';

/// Contacts selected for live chat based on plan / temporary checkboxes.
List<EmergencyContact> selectedLiveChatContacts(EmergencyPlanUIState state) {
  final contacts = <EmergencyContact>[];
  if (state.liveChatIncludePlanContacts) {
    contacts.addAll(state.plan.contacts);
  }
  if (state.liveChatIncludeTemporaryContacts) {
    contacts.addAll(state.temporaryContacts);
  }
  return dedupeEmergencyContactsByEmail(contacts);
}

/// Contacts that receive SMS/email alerts (plan contacts plus temporary when
/// included in live chat).
List<EmergencyContact> emergencyAlertContacts(EmergencyPlanUIState state) {
  final contacts = <EmergencyContact>[...state.plan.contacts];
  if (state.enableLiveChat && state.liveChatIncludeTemporaryContacts) {
    contacts.addAll(state.temporaryContacts);
  }
  return dedupeEmergencyContactsByEmail(contacts);
}

List<EmergencyContact> dedupeEmergencyContactsByEmail(
  List<EmergencyContact> contacts,
) {
  final seen = <String>{};
  final result = <EmergencyContact>[];
  for (final contact in contacts) {
    final email = normalizeContactEmail(contact.email);
    final key = email.isNotEmpty ? email : '${contact.name}|${contact.phone}';
    if (seen.add(key)) {
      result.add(contact);
    }
  }
  return result;
}

bool hasLiveChatContactSelection(EmergencyPlanUIState state) {
  if (!state.enableLiveChat) return true;
  if (!state.liveChatIncludePlanContacts &&
      !state.liveChatIncludeTemporaryContacts) {
    return false;
  }
  return selectedLiveChatContacts(state).isNotEmpty;
}

String normalizeContactEmail(String email) =>
    email.replaceAll(RegExp(r'\s+'), '').toLowerCase();

String normalizeContactPhone(String phone) =>
    phone.replaceAll(RegExp(r'\D'), '');

/// Guest invite URL for a contact (includes their name when provided).
String liveChatInviteWebUrl(String sessionId, {String? contactName}) =>
    liveChatInviteJoinUrl(sessionId, name: contactName);

bool shouldIncludeLiveChatLinkInNotifications(EmergencyPlanUIState state) =>
    state.enableLiveChat && hasLiveChatContactSelection(state);

/// Placeholder names stored before guest chat / notifications had richer fallbacks.
bool isPlaceholderEmergencyOwnerName(String? name) {
  final normalized = name?.trim().toLowerCase();
  return normalized == null ||
      normalized.isEmpty ||
      normalized == 'a user' ||
      normalized == 'emergency declarer';
}

/// Best available declarer name for storage, alerts, and live chat (null if unknown).
String? resolveEmergencyOwnerDisplayNameForStorage(
  EmergencyPlanUIState state, {
  String? accountDisplayName,
}) {
  final fullName = state.plan.fullName.trim();
  if (fullName.isNotEmpty) return fullName;

  final preferredName = state.plan.preferredName.trim();
  if (preferredName.isNotEmpty) return preferredName;

  final accountName = accountDisplayName?.trim();
  if (accountName != null && accountName.isNotEmpty) return accountName;

  return null;
}

/// Label shown in guest UI / notifications when [storedName] is missing.
String emergencyOwnerDisplayLabel(String? storedName) {
  if (isPlaceholderEmergencyOwnerName(storedName)) {
    return 'Emergency Declarer';
  }
  return storedName!.trim();
}

/// Backwards-compatible helper for call sites that expect a non-null string.
String resolveEmergencyOwnerDisplayName(
  EmergencyPlanUIState state, {
  String? accountDisplayName,
}) {
  return resolveEmergencyOwnerDisplayNameForStorage(
        state,
        accountDisplayName: accountDisplayName,
      ) ??
      'Emergency Declarer';
}

/// Snapshot of contacts invited to live chat (stored on emergency_sessions).
List<Map<String, String>> liveChatInvitedContactsPayload(
  EmergencyPlanUIState state,
) {
  final payload = <Map<String, String>>[];
  final seen = <String>{};
  void addContact(String name, String kind) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final key = trimmed.toLowerCase();
    if (seen.add(key)) {
      payload.add({'name': trimmed, 'kind': kind});
    }
  }

  if (state.liveChatIncludePlanContacts) {
    for (final contact in state.plan.contacts) {
      addContact(contact.name, 'plan');
    }
  }
  if (state.liveChatIncludeTemporaryContacts) {
    for (final contact in state.temporaryContacts) {
      addContact(contact.name, 'temporary');
    }
  }
  return payload;
}

String liveChatInviteeNameKey(String? name) =>
    name?.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') ?? '';

/// Keeps everyone already invited and adds any newly selected members.
/// Guest chat member lists are cumulative — prior invite links stay valid.
List<Map<String, String>> mergeStoredLiveChatInvitedContacts({
  required List<Map<String, String>> previouslyInvited,
  required List<Map<String, String>> currentSelection,
  Iterable<EmergencyContact> additionalContacts = const [],
}) {
  final merged = <Map<String, String>>[];
  final seen = <String>{};

  void addRow(Map<String, String> row) {
    final name = row['name']?.trim() ?? '';
    final key = liveChatInviteeNameKey(name);
    if (key.isEmpty || !seen.add(key)) return;
    merged.add({
      'name': name,
      'kind': row['kind']?.trim().isNotEmpty == true
          ? row['kind']!.trim()
          : 'plan',
    });
  }

  void addContact(EmergencyContact contact, {String kind = 'temporary'}) {
    addRow({'name': contact.name.trim(), 'kind': kind});
  }

  for (final row in previouslyInvited) {
    addRow(row);
  }
  for (final row in currentSelection) {
    addRow(row);
  }
  for (final contact in additionalContacts) {
    addContact(contact);
  }

  return merged;
}

/// Contacts in [current] that were not already in [previouslyInvited] (by name).
/// Used on emergency update so only new members get a fresh personalized link.
List<EmergencyContact> newlyAddedLiveChatContacts({
  required List<EmergencyContact> current,
  required List<Map<String, String>> previouslyInvited,
}) {
  final previousNames = <String>{};
  for (final row in previouslyInvited) {
    final key = liveChatInviteeNameKey(row['name']);
    if (key.isNotEmpty) previousNames.add(key);
  }

  final result = <EmergencyContact>[];
  final seen = <String>{};
  for (final contact in current) {
    final key = liveChatInviteeNameKey(contact.name);
    if (key.isEmpty || !seen.add(key)) continue;
    if (previousNames.contains(key)) continue;
    result.add(contact);
  }
  return result;
}
