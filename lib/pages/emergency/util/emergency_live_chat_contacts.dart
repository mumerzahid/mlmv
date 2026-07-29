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

/// Contacts that receive SMS/email alerts (plan contacts plus any temporary
/// last-minute recipients).
List<EmergencyContact> emergencyAlertContacts(EmergencyPlanUIState state) {
  final contacts = <EmergencyContact>[
    ...state.plan.contacts,
    ...state.temporaryContacts,
  ];
  return dedupeEmergencyContactsByEmail(contacts);
}

List<EmergencyContact> dedupeEmergencyContactsByEmail(
  List<EmergencyContact> contacts,
) {
  final seen = <String>{};
  final result = <EmergencyContact>[];
  for (final contact in contacts) {
    final key = emergencyContactNotifyKey(contact);
    if (key.isEmpty || !seen.add(key)) continue;
    result.add(contact);
  }
  return result;
}

/// Stable identity for SMS/email invitation dedupe within one emergency session.
/// Prefers email, then phone, then name.
String emergencyContactNotifyKey(EmergencyContact contact) {
  final email = normalizeContactEmail(contact.email);
  if (email.isNotEmpty) return 'e:$email';
  final phone = normalizeContactPhone(contact.phone);
  if (phone.isNotEmpty) return 'p:$phone';
  final name = contact.name.trim().toLowerCase();
  return name.isEmpty ? '' : 'n:$name';
}

/// What SMS/email content a contact has already received for this session.
class EmergencyAlertReceipt {
  const EmergencyAlertReceipt({
    required this.contact,
    this.receivedAlert = false,
    this.receivedLiveChat = false,
    this.receivedLiveLocation = false,
  });

  final EmergencyContact contact;
  final bool receivedAlert;
  final bool receivedLiveChat;
  final bool receivedLiveLocation;

  EmergencyAlertReceipt copyWith({
    EmergencyContact? contact,
    bool? receivedAlert,
    bool? receivedLiveChat,
    bool? receivedLiveLocation,
  }) {
    return EmergencyAlertReceipt(
      contact: contact ?? this.contact,
      receivedAlert: receivedAlert ?? this.receivedAlert,
      receivedLiveChat: receivedLiveChat ?? this.receivedLiveChat,
      receivedLiveLocation:
          receivedLiveLocation ?? this.receivedLiveLocation,
    );
  }

  Map<String, dynamic> toJson() => {
        ...contact.toJson(),
        'received_alert': receivedAlert,
        'received_live_chat': receivedLiveChat,
        'received_live_location': receivedLiveLocation,
      };

  factory EmergencyAlertReceipt.fromJson(Map<String, dynamic> json) {
    final contact = EmergencyContact.fromJson(json);
    // Legacy rows (pre content flags): treat as "standard alert only".
    final hasFlags = json.containsKey('received_alert') ||
        json.containsKey('received_live_chat') ||
        json.containsKey('received_live_location');
    return EmergencyAlertReceipt(
      contact: contact,
      receivedAlert: hasFlags
          ? json['received_alert'] == true
          : true,
      receivedLiveChat: json['received_live_chat'] == true,
      receivedLiveLocation: json['received_live_location'] == true,
    );
  }
}

/// Per-contact SMS/email content for one dispatch batch.
class EmergencyAlertRecipientPlan {
  const EmergencyAlertRecipientPlan({
    required this.contact,
    required this.includeTrackingUrl,
    required this.includeLiveChatLink,
  });

  final EmergencyContact contact;
  final bool includeTrackingUrl;
  final bool includeLiveChatLink;
}

/// Who should get the next SMS/email and which links to include.
class EmergencyAlertDispatch {
  const EmergencyAlertDispatch({
    required this.recipientPlans,
  });

  final List<EmergencyAlertRecipientPlan> recipientPlans;

  bool get isEmpty => recipientPlans.isEmpty;

  List<EmergencyContact> get recipients =>
      recipientPlans.map((plan) => plan.contact).toList();

  List<EmergencyContact> get liveChatRecipients => recipientPlans
      .where((plan) => plan.includeLiveChatLink)
      .map((plan) => plan.contact)
      .toList();

  bool get showTrackingUrl =>
      recipientPlans.any((plan) => plan.includeTrackingUrl);
}

/// Builds the next alert batch from current settings vs prior receipt flags.
EmergencyAlertDispatch planEmergencyAlertDispatch({
  required List<EmergencyContact> alertContacts,
  required List<EmergencyAlertReceipt> previousReceipts,
  required List<EmergencyContact> liveChatContacts,
  required bool liveChatEnabled,
  required bool liveLocationEnabled,
  bool previousLiveLocationEnabled = false,
}) {
  final previousByKey = <String, EmergencyAlertReceipt>{};
  for (final receipt in previousReceipts) {
    final key = emergencyContactNotifyKey(receipt.contact);
    if (key.isNotEmpty) previousByKey[key] = receipt;
  }

  final liveChatKeys = <String>{
    if (liveChatEnabled)
      for (final c in liveChatContacts)
        if (emergencyContactNotifyKey(c).isNotEmpty)
          emergencyContactNotifyKey(c),
  };

  // Location was off on the session and is now on → everyone who gets alerts
  // must receive the TRACK LIVE link (even if a receipt flag was wrong).
  final locationJustEnabled =
      liveLocationEnabled && !previousLiveLocationEnabled;

  final recipientPlans = <EmergencyAlertRecipientPlan>[];
  final seen = <String>{};

  for (final contact in dedupeEmergencyContactsByEmail(alertContacts)) {
    final key = emergencyContactNotifyKey(contact);
    if (key.isEmpty || !seen.add(key)) continue;

    final prev = previousByKey[key];
    final wantsChat = liveChatKeys.contains(key);

    final needsAlert = prev == null || !prev.receivedAlert;
    final needsChat = wantsChat && (prev == null || !prev.receivedLiveChat);
    final needsLocation = liveLocationEnabled &&
        (prev == null ||
            !prev.receivedLiveLocation ||
            locationJustEnabled);

    if (!needsAlert && !needsChat && !needsLocation) continue;

    // Location-only follow-up: embed TRACK LIVE when location was missing.
    // Live-chat follow-up: use the full alert format (tracking + chat when enabled).
    final includeLiveChatLink = wantsChat && (needsChat || needsAlert);
    final includeTrackingUrl = liveLocationEnabled &&
        (needsLocation || needsChat || needsAlert);

    recipientPlans.add(
      EmergencyAlertRecipientPlan(
        contact: contact,
        includeTrackingUrl: includeTrackingUrl,
        includeLiveChatLink: includeLiveChatLink,
      ),
    );
  }

  return EmergencyAlertDispatch(recipientPlans: recipientPlans);
}

/// Merges prior receipts with what this dispatch is about to send.
List<EmergencyAlertReceipt> mergeAlertReceiptsAfterDispatch({
  required List<EmergencyAlertReceipt> previousReceipts,
  required EmergencyAlertDispatch dispatch,
  required bool liveLocationEnabled,
}) {
  final byKey = <String, EmergencyAlertReceipt>{};
  for (final receipt in previousReceipts) {
    final key = emergencyContactNotifyKey(receipt.contact);
    if (key.isNotEmpty) byKey[key] = receipt;
  }

  for (final plan in dispatch.recipientPlans) {
    final key = emergencyContactNotifyKey(plan.contact);
    if (key.isEmpty) continue;
    final prev = byKey[key];
    byKey[key] = EmergencyAlertReceipt(
      contact: plan.contact,
      receivedAlert: true,
      receivedLiveChat:
          (prev?.receivedLiveChat ?? false) || plan.includeLiveChatLink,
      receivedLiveLocation: (prev?.receivedLiveLocation ?? false) ||
          plan.includeTrackingUrl,
    );
  }

  return byKey.values.toList();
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

/// Twilio expects E.164 (e.g. +64211234567, +923001234567).
String formatPhoneForTwilio(String phone) {
  final trimmed = phone.trim();
  if (trimmed.isEmpty) return trimmed;
  if (trimmed.startsWith('+')) return trimmed;

  final digits = normalizeContactPhone(trimmed);
  if (digits.isEmpty) return trimmed;

  // Pakistan: already includes country code (923XXXXXXXXX).
  if (digits.startsWith('92')) return '+$digits';

  // Pakistan local mobile: 03XX XXXXXXX (11 digits).
  if (digits.startsWith('03') && digits.length == 11) {
    return '+92${digits.substring(1)}';
  }

  // Pakistan mobile without leading 0: 3XX XXXXXXX (10 digits).
  if (digits.startsWith('3') && digits.length == 10) {
    return '+92$digits';
  }

  // New Zealand: already includes country code.
  if (digits.startsWith('64')) return '+$digits';

  // New Zealand local: 0XXXXXXXXX.
  if (digits.startsWith('0') && digits.length >= 9) {
    return '+64${digits.substring(1)}';
  }

  // Any other international digits-only number missing "+".
  if (digits.length >= 11 && digits.length <= 15) {
    return '+$digits';
  }

  return trimmed;
}

/// Best display name to pack into a personalized guest invite link.
String emergencyInviteContactName(EmergencyContact contact) {
  final name = contact.name.trim();
  if (name.isNotEmpty) return name;
  final email = contact.email.trim();
  if (email.isNotEmpty) {
    final local = email.split('@').first.trim();
    if (local.isNotEmpty) return local;
  }
  final phone = contact.phone.trim();
  if (phone.isNotEmpty) return phone;
  return 'Guest';
}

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
