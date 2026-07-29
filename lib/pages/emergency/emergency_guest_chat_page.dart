import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:peer_support_mlmv/api/files.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_guest_chat_repository.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_guest_identity_store.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_guest_invite_token.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_live_chat_contacts.dart';
import 'package:peer_support_mlmv/state/guest_supabase_client.dart';
import 'package:peer_support_mlmv/util/mock_data.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const _kAccent = AppTheme.emergencyEmergencyColor;
const _kPinkSoft = Color(0xFFFDF2F2);
const _kPinkBubble = Color(0xFFFCE8E8);
const _kGrayBubble = Color(0xFFF3F4F6);
const _kBorder = Color(0xFFE5E7EB);
const _kMuted = Color(0xFF6B7280);
const _kText = Color(0xFF111827);
const _kEmergencyDeclarerLabel = 'Emergency Declarer';
const _kParticipantLabel = 'Participant';

/// Guest live chat — no Auth0. Opens from shared session invite link.
///
/// Identity always comes from the invite token (contact name packed when the
/// SMS/email was sent). Guests are never asked to type a name.
class EmergencyGuestChatPage extends HookConsumerWidget {
  const EmergencyGuestChatPage({
    super.key,
    required this.sessionId,
    this.prefillName,
  });

  final String sessionId;
  final String? prefillName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo =
        EmergencyGuestChatRepository(ref.watch(guestSupabaseClientProvider));
    final guestId = useState<String?>(null);
    final displayName = useState<String?>(null);
    final messageController = useTextEditingController();
    final messages = useState<List<EmergencyChatMessage>>([]);
    final incidentType = useState('Emergency');
    final ownerName = useState<String?>(null);
    final ownerUserId = useState<String?>(null);
    final invitedContacts =
        useMemoized(() => ValueNotifier<List<GuestInvitedContact>>(const []));

    useEffect(
      () => invitedContacts.dispose,
      [invitedContacts],
    );
    /// Contact name encoded in the invite link (identity for member-list "You").
    final inviteLinkName = useState<String?>(null);
    final loadError = useState<String?>(null);
    final isLoading = useState(true);
    final isSending = useState(false);
    final chatReady = useState(false);
    final resolvedSessionId = useState(sessionId);
    /// When invite token has no name, invitee taps their name from this list.
    final pendingInviteeChoices = useState<List<String>>(const []);

    Future<void> refreshMessages() async {
      final list = await repo.fetchMessages(resolvedSessionId.value);
      messages.value = list;
    }

    Future<bool> refreshChatInfo(String sid) async {
      final info = await repo.fetchChatInfo(sid);
      if (!info.ok) {
        if (info.error == 'not_live') {
          loadError.value = 'This emergency is no longer live.';
        }
        return false;
      }
      incidentType.value = info.incidentType ?? 'Emergency';
      ownerName.value = info.ownerName;
      ownerUserId.value = info.ownerUserId;
      invitedContacts.value = info.invitedContacts;
      return true;
    }

    useEffect(
      () {
        var cancelled = false;

        Future<void> finishJoin(String sid, String name) async {
          inviteLinkName.value = name;
          displayName.value = name;
          pendingInviteeChoices.value = const [];

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('emergency_guest_name_$sid', name);

          await refreshMessages();
          if (cancelled) return;

          guestId.value = resolveEmergencyGuestIdFromHistory(
            messages: messages.value,
            inviteName: name,
          );
          isLoading.value = false;
          chatReady.value = true;
        }

        Future<void> bootstrap() async {
          // Merge GoRouter props + browser URL (prefer payload that has a name).
          final fromUrl = resolveGuestInviteFromUris([Uri.base]);
          var sid = sessionId.trim();
          var nameFromLink = prefillName?.trim();
          if (sid.isEmpty) {
            sid = fromUrl?.sessionId.trim() ?? '';
          }
          if (nameFromLink == null || nameFromLink.isEmpty) {
            nameFromLink = fromUrl?.name?.trim();
          }
          final urlSid = fromUrl?.sessionId.trim() ?? '';
          final urlName = fromUrl?.name?.trim();
          if (urlSid.isNotEmpty && (sid.isEmpty || urlSid == sid)) {
            sid = urlSid;
          }
          if (urlName != null && urlName.isNotEmpty) {
            nameFromLink = urlName;
          }

          resolvedSessionId.value = sid;
          debugPrint(
            '[GuestChat] bootstrap sid=$sid nameFromLink=$nameFromLink '
            'prefill=$prefillName fromUrl=$fromUrl Uri.base=${Uri.base}',
          );

          if (sid.isEmpty) {
            loadError.value = 'This invite link is invalid.';
            isLoading.value = false;
            return;
          }

          final info = await repo.fetchChatInfo(sid);
          if (cancelled) return;
          if (!info.ok) {
            loadError.value = switch (info.error) {
              'not_live' => 'This emergency is no longer live.',
              'not_found' => 'This invite link is invalid or expired.',
              'guest_rpc_missing' =>
                'Live chat is not available yet on the server. '
                    'Ask the app team to run the guest live chat Supabase migration.',
              _ =>
                'Could not open this live chat. '
                    '${info.error != null && info.error!.isNotEmpty ? "(${info.error})" : "The link may be invalid."}',
            };
            isLoading.value = false;
            return;
          }

          incidentType.value = info.incidentType ?? 'Emergency';
          ownerName.value = info.ownerName;
          ownerUserId.value = info.ownerUserId;
          invitedContacts.value = info.invitedContacts;

          if (nameFromLink == null || nameFromLink.isEmpty) {
            final prefs = await SharedPreferences.getInstance();
            final saved = prefs.getString('emergency_guest_name_$sid')?.trim();
            if (saved != null && saved.isNotEmpty) {
              nameFromLink = saved;
            }
          }

          if (nameFromLink == null || nameFromLink.isEmpty) {
            final invitedNames = info.invitedContacts
                .map((c) => c.name.trim())
                .where((n) => n.isNotEmpty)
                .toSet()
                .toList();
            if (invitedNames.length == 1) {
              nameFromLink = invitedNames.first;
            } else if (invitedNames.isNotEmpty) {
              pendingInviteeChoices.value = invitedNames;
              isLoading.value = false;
              return;
            } else {
              loadError.value =
                  'This invite link is missing your name. '
                  'Please open the personalized link from your SMS or email invitation.';
              isLoading.value = false;
              return;
            }
          }

          await finishJoin(sid, nameFromLink);
        }

        bootstrap();
        return () {
          cancelled = true;
        };
      },
      [sessionId, prefillName],
    );

    // Poll messages/members once the guest has joined chat.
    useEffect(
      () {
        if (!chatReady.value) return null;
        final sid = resolvedSessionId.value;
        if (sid.trim().isEmpty) return null;
        var cancelled = false;
        var pollInFlight = false;
        final poll = Timer.periodic(const Duration(seconds: 3), (_) async {
          if (displayName.value == null || cancelled || pollInFlight) return;
          pollInFlight = true;
          try {
            await refreshChatInfo(sid);
            if (cancelled) return;
            await refreshMessages();
            if (cancelled) return;
            guestId.value = resolveEmergencyGuestIdFromHistory(
              messages: messages.value,
              inviteName: displayName.value ?? inviteLinkName.value,
              fallbackGuestId: guestId.value,
            );
          } finally {
            pollInFlight = false;
          }
        });
        return () {
          cancelled = true;
          poll.cancel();
        };
      },
      [chatReady.value, resolvedSessionId.value],
    );

    Future<void> selectInviteeName(String name) async {
      final sid = resolvedSessionId.value.trim();
      final trimmed = name.trim();
      if (sid.isEmpty || trimmed.isEmpty) return;
      isLoading.value = true;
      pendingInviteeChoices.value = const [];
      inviteLinkName.value = trimmed;
      displayName.value = trimmed;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('emergency_guest_name_$sid', trimmed);
      await refreshMessages();
      guestId.value = resolveEmergencyGuestIdFromHistory(
        messages: messages.value,
        inviteName: trimmed,
      );
      isLoading.value = false;
      chatReady.value = true;
    }

    Future<void> send() async {
      final body = messageController.text.trim();
      final name = displayName.value;
      if (body.isEmpty || name == null || isSending.value) return;

      // Always resolve from live history so browser switches stay consistent.
      final id = resolveEmergencyGuestIdFromHistory(
        messages: messages.value,
        inviteName: name,
        fallbackGuestId: guestId.value,
      );
      guestId.value = id;

      isSending.value = true;
      final sent = await repo.sendMessage(
        sessionId: resolvedSessionId.value,
        guestId: id,
        displayName: name,
        body: body,
      );
      isSending.value = false;
      if (sent != null) {
        messageController.clear();
        await refreshMessages();
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not send message. The emergency may have ended.',
            ),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : loadError.value != null
                      ? _ErrorPanel(message: loadError.value!)
                      : pendingInviteeChoices.value.isNotEmpty
                          ? _InviteePicker(
                              names: pendingInviteeChoices.value,
                              onSelect: selectInviteeName,
                            )
                          : !chatReady.value
                              ? const _ErrorPanel(
                                  message:
                                      'This invite link is missing your name. '
                                      'Please open the personalized link from your SMS or email invitation.',
                                )
                              : ValueListenableBuilder<List<GuestInvitedContact>>(
                                  valueListenable: invitedContacts,
                                  builder: (context, invited, _) {
                                    return _GuestChatShell(
                                      incidentType: incidentType.value,
                                      ownerName: ownerName.value,
                                      ownerUserId: ownerUserId.value,
                                      invitedContacts: invited,
                                      invitedContactsListenable: invitedContacts,
                                      guestSenderId: 'guest:${guestId.value}',
                                      guestDisplayName: displayName.value ?? '',
                                      inviteLinkName: inviteLinkName.value,
                                      messages: messages.value,
                                      messageController: messageController,
                                      isSending: isSending.value,
                                      onSend: send,
                                    );
                                  },
                                ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestChatMember {
  const _GuestChatMember({
    required this.name,
    required this.roleLabel,
    this.userId,
    this.isGuest = false,
    this.isCurrentUser = false,
  });

  final String name;
  final String roleLabel;
  final String? userId;
  final bool isGuest;
  final bool isCurrentUser;
}

String? _ownerNameFromSystemMessage(List<EmergencyChatMessage> messages) {
  for (final message in messages) {
    if (!message.isSystem) continue;
    final match =
        RegExp(r'^(.+?) declared an emergency').firstMatch(message.body);
    final name = match?.group(1)?.trim();
    if (name != null && name.isNotEmpty) return name;
  }
  return null;
}

String? _ownerNameFromOwnerMessages(
  List<EmergencyChatMessage> messages,
  String? ownerUserId,
) {
  final ownerId = ownerUserId?.trim();
  if (ownerId == null || ownerId.isEmpty) return null;

  for (final message in messages.reversed) {
    if (message.isSystem) continue;
    if (message.senderId != ownerId) continue;
    final name = message.senderName.trim();
    if (!isPlaceholderEmergencyOwnerName(name)) return name;
  }
  return null;
}

String? _resolveOwnerName(
  String? ownerName,
  List<EmergencyChatMessage> messages, {
  String? ownerUserId,
}) {
  final fromServer = ownerName?.trim();
  if (!isPlaceholderEmergencyOwnerName(fromServer)) return fromServer;
  final fromSystem = _ownerNameFromSystemMessage(messages);
  if (!isPlaceholderEmergencyOwnerName(fromSystem)) return fromSystem;
  return _ownerNameFromOwnerMessages(messages, ownerUserId);
}

bool _hasDeclarerProfile(String? resolvedName) =>
    !isPlaceholderEmergencyOwnerName(resolvedName);

String _contactInitials(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) {
    final word = words.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${words.first[0]}${words.last[0]}'.toUpperCase();
}

Color _contactAvatarColor(String seed, Brightness brightness) =>
    randomColor(seed.hashCode, brightness: brightness);

bool _isEmergencyDeclarerMessage(
  EmergencyChatMessage message,
  String? ownerName,
  List<EmergencyChatMessage> messages, {
  String? ownerUserId,
}) {
  if (message.isSystem || message.senderId.startsWith('guest:')) return false;
  final ownerId = ownerUserId?.trim();
  if (ownerId != null &&
      ownerId.isNotEmpty &&
      message.senderId.trim() == ownerId) {
    return true;
  }
  final resolvedOwnerName = _resolveOwnerName(
    ownerName,
    messages,
    ownerUserId: ownerUserId,
  );
  if (!_hasDeclarerProfile(resolvedOwnerName)) return false;
  return message.senderName.trim().toLowerCase() ==
      resolvedOwnerName!.trim().toLowerCase();
}

String? _normalizeMemberName(String? name) {
  final normalized = name?.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (normalized == null || normalized.isEmpty) return null;
  return normalized;
}

bool _isCurrentGuestInvitee({
  required String inviteeName,
  String? guestDisplayName,
  String? inviteLinkName,
}) {
  final inviteeKey = _normalizeMemberName(inviteeName);
  if (inviteeKey == null) return false;
  final linkKey = _normalizeMemberName(inviteLinkName);
  if (linkKey != null && linkKey == inviteeKey) return true;
  final displayKey = _normalizeMemberName(guestDisplayName);
  return displayKey != null && displayKey == inviteeKey;
}

_GuestChatMember _buildGuestDeclarerMember({
  required String? ownerName,
  required String? ownerUserId,
  required List<EmergencyChatMessage> messages,
}) {
  final resolvedOwnerName = _resolveOwnerName(
    ownerName,
    messages,
    ownerUserId: ownerUserId,
  );

  if (_hasDeclarerProfile(resolvedOwnerName)) {
    return _GuestChatMember(
      userId: ownerUserId,
      name: resolvedOwnerName!.trim(),
      roleLabel: _kEmergencyDeclarerLabel,
    );
  }

  return _GuestChatMember(
    userId: ownerUserId,
    name: _kEmergencyDeclarerLabel,
    roleLabel: _kEmergencyDeclarerLabel,
  );
}

/// Group members: emergency declarer + original invited contacts only.
/// Never includes people who only joined later via the invite link.
List<_GuestChatMember> _buildGuestMemberDialogList({
  required String? ownerName,
  required String? ownerUserId,
  required List<GuestInvitedContact> invitedContacts,
  required List<EmergencyChatMessage> messages,
  String? currentGuestDisplayName,
  String? inviteLinkName,
}) {
  final declarer = _buildGuestDeclarerMember(
    ownerName: ownerName,
    ownerUserId: ownerUserId,
    messages: messages,
  );
  final members = <_GuestChatMember>[declarer];

  final declarerKey = _hasDeclarerProfile(declarer.name)
      ? _normalizeMemberName(declarer.name)
      : null;
  final seenInviteeNames = <String>{};

  for (final contact in invitedContacts) {
    final name = contact.name.trim();
    if (name.isEmpty) continue;
    final nameKey = _normalizeMemberName(name);
    if (nameKey == null) continue;
    // One row per invitee; never list the declarer again as a participant.
    if (!seenInviteeNames.add(nameKey)) continue;
    if (declarerKey != null && nameKey == declarerKey) continue;

    members.add(
      _GuestChatMember(
        name: name,
        roleLabel: _kParticipantLabel,
        isGuest: true,
        isCurrentUser: _isCurrentGuestInvitee(
          inviteeName: name,
          guestDisplayName: currentGuestDisplayName,
          inviteLinkName: inviteLinkName,
        ),
      ),
    );
  }

  members.sort((a, b) {
    if (a.roleLabel == _kEmergencyDeclarerLabel) return -1;
    if (b.roleLabel == _kEmergencyDeclarerLabel) return 1;
    if (a.isCurrentUser) return -1;
    if (b.isCurrentUser) return 1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });

  return members;
}

class _GuestProfileAvatar extends HookWidget {
  const _GuestProfileAvatar({
    required this.name,
    this.userId,
    this.size = 40,
    this.elevated = false,
    this.isEmergencyDeclarer = false,
  });

  final String name;
  final String? userId;
  final double size;
  final bool elevated;
  final bool isEmergencyDeclarer;

  @override
  Widget build(BuildContext context) {
    final imageUrl = useState<Uri?>(null);
    final canLoadProfile =
        userId != null && userId!.isNotEmpty && !userId!.startsWith('guest:');

    useEffect(
      () {
        if (!canLoadProfile) return null;
        var cancelled = false;
        FilesApi.tryGetPublicUrl(UserId(userId!)).then((url) {
          if (!cancelled) imageUrl.value = url;
        });
        return () => cancelled = true;
      },
      [userId, canLoadProfile],
    );

    final url = imageUrl.value;
    if (url != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: NetworkImage(url.toString()),
      );
    }

    return _GuestInitialAvatar(
      name: name,
      size: size,
      elevated: elevated,
      isEmergencyDeclarer: isEmergencyDeclarer,
    );
  }
}

class _GuestInitialAvatar extends StatelessWidget {
  const _GuestInitialAvatar({
    required this.name,
    required this.size,
    this.elevated = false,
    this.isEmergencyDeclarer = false,
  });

  final String name;
  final double size;
  final bool elevated;
  final bool isEmergencyDeclarer;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final background = isEmergencyDeclarer
        ? _kAccent
        : _contactAvatarColor(name, brightness);
    final initials = _contactInitials(name);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            background,
            Color.lerp(background, Colors.black, 0.12) ?? background,
          ],
        ),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: background.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.38,
          letterSpacing: -0.4,
          height: 1,
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, size: 48, color: Colors.red.shade700),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
      ],
    );
  }
}

/// Pick from invited names when the link token has no embedded name.
class _InviteePicker extends StatelessWidget {
  const _InviteePicker({
    required this.names,
    required this.onSelect,
  });

  final List<String> names;
  final Future<void> Function(String name) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.group_outlined, color: _kAccent, size: 40),
          const SizedBox(height: 16),
          Text(
            'Who are you?',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Select your name from the invited contacts to join the live chat.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _kMuted,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          for (final name in names) ...[
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _kAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => onSelect(name),
              child: Text(name),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _GuestChatShell extends StatelessWidget {
  const _GuestChatShell({
    required this.incidentType,
    required this.ownerName,
    required this.ownerUserId,
    required this.invitedContacts,
    required this.invitedContactsListenable,
    required this.guestSenderId,
    required this.guestDisplayName,
    this.inviteLinkName,
    required this.messages,
    required this.messageController,
    required this.isSending,
    required this.onSend,
  });

  final String incidentType;
  final String? ownerName;
  final String? ownerUserId;
  final List<GuestInvitedContact> invitedContacts;
  final ValueNotifier<List<GuestInvitedContact>> invitedContactsListenable;
  final String guestSenderId;
  final String guestDisplayName;
  final String? inviteLinkName;
  final List<EmergencyChatMessage> messages;
  final TextEditingController messageController;
  final bool isSending;
  final VoidCallback onSend;

  void _showMembersDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _GuestMembersDialog(
          ownerName: ownerName,
          ownerUserId: ownerUserId,
          invitedContactsListenable: invitedContactsListenable,
          messages: messages,
          guestDisplayName: guestDisplayName,
          inviteLinkName: inviteLinkName,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final declarer = _buildGuestDeclarerMember(
      ownerName: ownerName,
      ownerUserId: ownerUserId,
      messages: messages,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: _GuestDeclarerBanner(
              declarerName: declarer.name,
              incidentType: incidentType,
              onShowMembers: () => _showMembersDialog(context),
            ),
          ),
          Expanded(
            child: _GuestMessageList(
              messages: messages,
              guestSenderId: guestSenderId,
              guestDisplayName: inviteLinkName?.trim().isNotEmpty == true
                  ? inviteLinkName!.trim()
                  : guestDisplayName,
              ownerName: ownerName,
              ownerUserId: ownerUserId,
              incidentType: incidentType,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: _GuestInputBar(
              textController: messageController,
              isSending: isSending,
              onSend: onSend,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 14, color: _kMuted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Messages are visible to all group members.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _kMuted,
                          fontSize: 11,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestMembersDialog extends StatelessWidget {
  const _GuestMembersDialog({
    required this.ownerName,
    required this.ownerUserId,
    required this.invitedContactsListenable,
    required this.messages,
    required this.guestDisplayName,
    this.inviteLinkName,
  });

  final String? ownerName;
  final String? ownerUserId;
  final ValueNotifier<List<GuestInvitedContact>> invitedContactsListenable;
  final List<EmergencyChatMessage> messages;
  final String guestDisplayName;
  final String? inviteLinkName;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<GuestInvitedContact>>(
      valueListenable: invitedContactsListenable,
      builder: (context, invitedContacts, _) {
        final members = _buildGuestMemberDialogList(
          ownerName: ownerName,
          ownerUserId: ownerUserId,
          invitedContacts: invitedContacts,
          messages: messages,
          currentGuestDisplayName: guestDisplayName,
          inviteLinkName: inviteLinkName,
        );

        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Group members',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _kText,
                        ),
                  ),
                  const SizedBox(height: 16),
                  if (members.isEmpty)
                    Text(
                      'No members yet.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: _kMuted,
                          ),
                    )
                  else
                    ...members.map((member) {
                      final displayName =
                          member.isCurrentUser ? 'You' : member.name;
                      final avatarName = member.name;
                      final isDeclarer =
                          member.roleLabel == _kEmergencyDeclarerLabel;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          children: [
                            _GuestProfileAvatar(
                              name: avatarName,
                              userId: member.userId,
                              size: 44,
                              elevated: true,
                              isEmergencyDeclarer: isDeclarer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: _kText,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    member.roleLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: const Color(0xFF4B5563),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: _kAccent,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GuestDeclarerBanner extends StatelessWidget {
  const _GuestDeclarerBanner({
    required this.declarerName,
    required this.incidentType,
    required this.onShowMembers,
  });

  final String declarerName;
  final String incidentType;
  final VoidCallback onShowMembers;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _kPinkSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _GuestProfileAvatar(
            name: declarerName,
            size: 40,
            isEmergencyDeclarer: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  declarerName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _kText,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  incidentType,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _kMuted,
                      ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onShowMembers,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _kBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(10),
              minimumSize: const Size(40, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Icon(Icons.group_outlined, color: _kAccent, size: 20),
          ),
        ],
      ),
    );
  }
}

class _GuestMessageList extends StatelessWidget {
  const _GuestMessageList({
    required this.messages,
    required this.guestSenderId,
    required this.guestDisplayName,
    required this.ownerName,
    required this.ownerUserId,
    required this.incidentType,
  });

  final List<EmergencyChatMessage> messages;
  final String guestSenderId;
  final String guestDisplayName;
  final String? ownerName;
  final String? ownerUserId;
  final String incidentType;

  @override
  Widget build(BuildContext context) {
    final chatMessages = messages
        .where(
          (m) =>
              !m.isSystem ||
              !m.body.toLowerCase().contains('declared an emergency'),
        )
        .toList();
    final entries = _buildChatEntries(chatMessages);

    final topDateLabel = entries.isNotEmpty && entries.first is _DateEntry
        ? (entries.first as _DateEntry).label
        : 'Today';
    final rest = entries.isNotEmpty && entries.first is _DateEntry
        ? entries.sublist(1)
        : entries;

    final secureIntro = Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Text(
        'This is a secure emergency chat for $incidentType. '
        'All messages are visible to everyone in this chat.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: _kMuted,
              fontStyle: FontStyle.italic,
            ),
      ),
    );

    // reverse:true → first child sits at the bottom (near the input).
    final children = <Widget>[
      for (var i = rest.length - 1; i >= 0; i--)
        switch (rest[i]) {
          _DateEntry(:final label) => _DateSeparator(label: label),
          _MessageEntry(:final message) => _GuestMessageBubble(
              message: message,
              messages: messages,
              isMine: isEmergencyGuestMessageMine(
                message: message,
                myDisplayName: guestDisplayName,
                guestSenderId: guestSenderId,
              ),
              ownerName: ownerName,
              ownerUserId: ownerUserId,
            ),
        },
      secureIntro,
      _DateSeparator(label: topDateLabel),
    ];

    return ListView(
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      children: children,
    );
  }
}

sealed class _ChatEntry {}

class _DateEntry extends _ChatEntry {
  _DateEntry(this.label);
  final String label;
}

class _MessageEntry extends _ChatEntry {
  _MessageEntry(this.message);
  final EmergencyChatMessage message;
}

List<_ChatEntry> _buildChatEntries(List<EmergencyChatMessage> messages) {
  final entries = <_ChatEntry>[];
  DateTime? lastDay;

  for (final message in messages) {
    final day = DateTime(
      message.createdAt.year,
      message.createdAt.month,
      message.createdAt.day,
    );
    if (lastDay == null || day != lastDay) {
      entries.add(_DateEntry(_dayLabel(message.createdAt)));
      lastDay = day;
    }
    entries.add(_MessageEntry(message));
  }

  return entries;
}

String _dayLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final messageDay = DateTime(date.year, date.month, date.day);
  final diff = today.difference(messageDay).inDays;

  return switch (diff) {
    0 => 'Today',
    1 => 'Yesterday',
    _ => DateFormat('d MMM yyyy').format(date),
  };
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider(color: _kBorder)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _kGrayBubble,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: _kMuted,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          const Expanded(child: Divider(color: _kBorder)),
        ],
      ),
    );
  }
}

class _GuestMessageBubble extends StatelessWidget {
  const _GuestMessageBubble({
    required this.message,
    required this.messages,
    required this.isMine,
    required this.ownerName,
    required this.ownerUserId,
  });

  final EmergencyChatMessage message;
  final List<EmergencyChatMessage> messages;
  final bool isMine;
  final String? ownerName;
  final String? ownerUserId;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          message.body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: _kMuted,
                fontStyle: FontStyle.italic,
              ),
        ),
      );
    }

    final timeLabel = DateFormat('h:mm a').format(message.createdAt);
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.72;
    final senderName = message.senderName.isEmpty
        ? 'Invited contact'
        : message.senderName;
    final isDeclarer = _isEmergencyDeclarerMessage(
      message,
      ownerName,
      messages,
      ownerUserId: ownerUserId,
    );
    final resolvedOwnerName = _resolveOwnerName(
      ownerName,
      messages,
      ownerUserId: ownerUserId,
    );
    final declarerName = _hasDeclarerProfile(resolvedOwnerName)
        ? resolvedOwnerName!.trim()
        : _kEmergencyDeclarerLabel;
    final avatarName = isDeclarer ? declarerName : senderName;

    if (isMine) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxBubbleWidth),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _kPinkBubble,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'You',
                    style: TextStyle(
                      color: _kAccent,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (message.isLocation)
                    _LocationMessage(body: message.body)
                  else
                    Text(
                      message.body,
                      softWrap: true,
                      style: const TextStyle(color: _kText),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    timeLabel,
                    style: const TextStyle(
                      color: _kMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GuestProfileAvatar(
            name: avatarName,
            userId: isDeclarer ? null : message.senderId,
            size: 32,
            isEmergencyDeclarer: isDeclarer,
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxBubbleWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  avatarName,
                  style: const TextStyle(
                    color: _kAccent,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _kGrayBubble,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.isLocation)
                        _LocationMessage(body: message.body)
                      else
                        Text(
                          message.body,
                          softWrap: true,
                          style: const TextStyle(color: _kText),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        timeLabel,
                        style: const TextStyle(
                          color: _kMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestInputBar extends StatelessWidget {
  const _GuestInputBar({
    required this.textController,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController textController;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: textController,
            style: const TextStyle(color: _kText),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => onSend(),
            decoration: InputDecoration(
              hintText: 'Type a message...',
              hintStyle: const TextStyle(color: _kMuted),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: _kBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(
                  color: _kAccent.withValues(alpha: 0.55),
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: _kBorder),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: _kAccent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isSending ? null : onSend,
            child: SizedBox(
              width: 64,
              height: 48,
              child: Center(
                child: isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.send_rounded, color: Colors.white, size: 16),
                          Text(
                            'Send',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LocationMessage extends StatelessWidget {
  const _LocationMessage({required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(body);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on, size: 16, color: _kAccent),
            SizedBox(width: 4),
            Text(
              'Shared location',
              style: TextStyle(color: _kText),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (uri != null)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: _kAccent,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () =>
                launchUrl(uri, mode: LaunchMode.externalApplication),
            child: const Text('Open in Maps'),
          )
        else
          Text(body, style: const TextStyle(color: _kText)),
      ],
    );
  }
}
