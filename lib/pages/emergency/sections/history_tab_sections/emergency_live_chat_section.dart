import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_contact.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/location_provider.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/mock_data.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:url_launcher/url_launcher.dart';

const _kChatSideButtonWidth = 58.0;
/// Compact bar height; field scrolls internally for longer messages.
const _kChatInputBarHeight = 52.0;

class EmergencyLiveChatSection extends HookConsumerWidget {
  const EmergencyLiveChatSection({
    super.key,
    required this.sessionId,
    this.readOnly = false,
    this.showLocationButton = false,
    this.planContacts = const [],
    this.temporaryContacts = const [],
  });

  final String sessionId;
  final bool readOnly;

  /// Only the emergency declarer (session owner) can share location in chat.
  final bool showLocationButton;

  /// Plan contacts originally invited when the emergency was declared.
  final List<EmergencyContact> planContacts;

  /// Temporary contacts originally invited when the emergency was declared.
  final List<EmergencyContact> temporaryContacts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messagesAsync = ref.watch(emergencyChatMessagesProvider(sessionId));
    final participantsAsync =
        ref.watch(emergencyChatParticipantsProvider(sessionId));
    final currentUserId = ref.watch(currentUserIdProvider).valueOrNull;
    final textController = useTextEditingController();
    final isSending = useState(false);
    final isSharingLocation = useState(false);

    Future<void> onSend() async {
      final text = textController.text.trim();
      if (text.isEmpty || isSending.value) return;

      isSending.value = true;
      try {
        final sent = await sendEmergencyChatMessage(
          ref,
          sessionId: sessionId,
          body: text,
        );
        if (!context.mounted) return;
        if (sent) {
          textController.clear();
          FocusScope.of(context).unfocus();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not send message. Wait a moment and try again. If this '
                'keeps happening, check that emergency chat tables exist in '
                'Supabase.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } finally {
        isSending.value = false;
      }
    }

    Future<void> onShareLocation() async {
      if (isSharingLocation.value) return;
      isSharingLocation.value = true;
      try {
        final locationNotifier = ref.read(locationTrackingProvider.notifier);
        await locationNotifier.fetchInitialLocation();
        final position = ref.read(locationTrackingProvider).lastPosition;

        if (position == null) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not get your current location.'),
              ),
            );
          }
          return;
        }

        final mapsUrl =
            'https://www.google.com/maps?q=${position.latitude},${position.longitude}';
        final sent = await sendEmergencyChatMessage(
          ref,
          sessionId: sessionId,
          body: mapsUrl,
          messageType: EmergencyChatMessageType.location,
        );
        if (!context.mounted) return;
        if (!sent) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not share location.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } finally {
        isSharingLocation.value = false;
      }
    }

    final surface = Theme.of(context).colorScheme.surfaceContainerHighest;
    final borderColor =
        Theme.of(context).colorScheme.outline.withValues(alpha: 0.25);

    return Container(
      decoration: BoxDecoration(
        color: surface.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          participantsAsync.when(
            loading: () => const SizedBox(height: 56),
            error: (_, __) => const SizedBox(height: 56),
            data: (participants) => _ChatHeader(
              participants: participants,
              planContacts: planContacts,
              temporaryContacts: temporaryContacts,
              currentUserId: currentUserId?.value,
            ),
          ),
          Divider(height: 1, color: borderColor),
          SizedBox(
            height: 340,
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Could not load chat. Apply the Supabase migration for '
                    'emergency_messages.',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
              data: (messages) => _MessageList(
                messages: messages,
                currentUserId: currentUserId?.value,
              ),
            ),
          ),
          if (!readOnly) ...[
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: _ChatInputBar(
                showLocationButton: showLocationButton,
                textController: textController,
                isSending: isSending.value,
                isSharingLocation: isSharingLocation.value,
                onSend: onSend,
                onShareLocation: onShareLocation,
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.visibility_outlined,
                  size: 14,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(width: 6),
                Text(
                  'Messages are visible to all group members.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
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

class _ChatHeader extends ConsumerWidget {
  const _ChatHeader({
    required this.participants,
    required this.planContacts,
    required this.temporaryContacts,
    required this.currentUserId,
  });

  final List<EmergencyChatParticipant> participants;
  final List<EmergencyContact> planContacts;
  final List<EmergencyContact> temporaryContacts;
  final String? currentUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserName = currentUserId != null
        ? ref.watch(publicUserProvider(UserId(currentUserId!))).valueOrNull?.name
        : null;
    final members = _buildLiveChatMembers(
      participants: participants,
      planContacts: planContacts,
      temporaryContacts: temporaryContacts,
      currentUserId: currentUserId,
      currentUserDisplayName: currentUserName,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compactHeader = constraints.maxWidth < 340;

          return Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _AvatarStack(
                    members: members,
                    planContacts: planContacts,
                    temporaryContacts: temporaryContacts,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: members.isEmpty
                    ? null
                    : () => _showMembersSheet(context, ref, members),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: compactHeader ? 10 : 12,
                    vertical: 8,
                  ),
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(40, 36),
                ),
                child: const Center(
                  child: Icon(
                    Icons.people_outline,
                    size: 18,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showMembersSheet(
    BuildContext context,
    WidgetRef ref,
    List<_LiveChatMember> members,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.75;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Group members',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ...members.map((member) {
                    final resolvedName = member.userId != null
                        ? ref
                            .watch(
                              publicUserProvider(UserId(member.userId!)),
                            )
                            .valueOrNull
                            ?.name
                        : null;
                    final avatarName = (member.fallbackName ??
                            resolvedName ??
                            'Participant')
                        .trim();
                    final name = member.isCurrentUser ? 'You' : avatarName;
                    final roleLabel = member.displayRoleLabel;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: _MemberAvatar(
                        member: member,
                        size: 44,
                        displayName:
                            avatarName.isNotEmpty ? avatarName : name,
                        elevated: true,
                      ),
                      title: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        roleLabel,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

enum _LiveChatContactKind { plan, temporary }

class _LiveChatMember {
  const _LiveChatMember({
    this.userId,
    this.fallbackName,
    this.participantRole,
    this.inviteKind,
    this.isCurrentUser = false,
  });

  final String? userId;
  final String? fallbackName;
  final String? participantRole;
  final _LiveChatContactKind? inviteKind;
  final bool isCurrentUser;

  String get displayRoleLabel {
    if (participantRole == 'owner') return 'Emergency Declarer';
    return 'Participant';
  }
}

String _normalizeLiveChatMemberName(String? name) {
  final normalized = name?.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (normalized == null || normalized.isEmpty) return '';
  return normalized;
}

String _contactInitials(String name) {
  final parts =
      name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
  final words = parts.toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) {
    final word = words.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${words.first[0]}${words.last[0]}'.toUpperCase();
}

Color _contactAvatarColor(String seed, Brightness brightness) =>
    randomColor(seed.hashCode, brightness: brightness);

/// Member list = emergency declarer + original invited contacts only.
/// Does not include people who joined later through the invite link.
List<_LiveChatMember> _buildLiveChatMembers({
  required List<EmergencyChatParticipant> participants,
  required List<EmergencyContact> planContacts,
  required List<EmergencyContact> temporaryContacts,
  required String? currentUserId,
  String? currentUserDisplayName,
}) {
  final members = <_LiveChatMember>[];

  EmergencyChatParticipant? owner;
  for (final participant in participants) {
    if (participant.role == 'owner') {
      owner = participant;
      break;
    }
  }

  if (owner != null) {
    members.add(
      _LiveChatMember(
        userId: owner.userId,
        participantRole: 'owner',
        isCurrentUser: owner.userId == currentUserId,
      ),
    );
  }

  final ownerNameKey = _normalizeLiveChatMemberName(
    members.isNotEmpty ? members.first.fallbackName : null,
  );
  final currentNameKey = _normalizeLiveChatMemberName(currentUserDisplayName);
  final isCurrentUserInvitee = currentUserId != null &&
      owner?.userId != currentUserId &&
      currentNameKey.isNotEmpty;
  final seenInviteeNames = <String>{};

  void addInvitee(EmergencyContact contact, _LiveChatContactKind kind) {
    final name = contact.name.trim();
    if (name.isEmpty) return;
    final nameKey = _normalizeLiveChatMemberName(name);
    if (nameKey.isEmpty || !seenInviteeNames.add(nameKey)) return;
    if (ownerNameKey.isNotEmpty && nameKey == ownerNameKey) return;

    members.add(
      _LiveChatMember(
        fallbackName: name,
        inviteKind: kind,
        isCurrentUser: isCurrentUserInvitee && currentNameKey == nameKey,
      ),
    );
  }

  for (final contact in planContacts) {
    addInvitee(contact, _LiveChatContactKind.plan);
  }
  for (final contact in temporaryContacts) {
    addInvitee(contact, _LiveChatContactKind.temporary);
  }

  members.sort((a, b) {
    if (a.participantRole == 'owner') return -1;
    if (b.participantRole == 'owner') return 1;
    if (a.isCurrentUser) return -1;
    if (b.isCurrentUser) return 1;
    final aName = a.fallbackName ?? a.userId ?? '';
    final bName = b.fallbackName ?? b.userId ?? '';
    return aName.toLowerCase().compareTo(bName.toLowerCase());
  });

  return members;
}

class _AvatarStack extends ConsumerWidget {
  const _AvatarStack({
    required this.members,
    required this.planContacts,
    required this.temporaryContacts,
  });

  final List<_LiveChatMember> members;
  final List<EmergencyContact> planContacts;
  final List<EmergencyContact> temporaryContacts;

  static const _avatarSize = 32.0;
  static const _overlap = 11.0;
  static const _maxVisible = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (members.isEmpty) {
      return Text(
        'No members yet',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    final visible = members.take(_maxVisible).toList();
    final overflow = members.length - visible.length;
    final ringColor = Theme.of(context).colorScheme.surface;
    final step = _avatarSize - _overlap;
    final avatarCount = visible.length + (overflow > 0 ? 1 : 0);
    final stackWidth = _avatarSize + (avatarCount - 1) * step;

    return SizedBox(
      height: _avatarSize,
      width: stackWidth,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < visible.length; i++)
            Positioned(
              left: i * step,
              child: _MemberAvatar(
                key: ValueKey(
                  visible[i].userId ??
                      visible[i].fallbackName ??
                      'member-$i',
                ),
                member: visible[i],
                size: _avatarSize,
                displayName: _memberDisplayName(
                  ref,
                  visible[i],
                  planContacts: planContacts,
                  temporaryContacts: temporaryContacts,
                ),
                ringColor: ringColor,
              ),
            ),
          if (overflow > 0)
            Positioned(
              left: visible.length * step,
              child: _OverflowAvatar(
                count: overflow,
                size: _avatarSize,
                ringColor: ringColor,
              ),
            ),
        ],
      ),
    );
  }
}

String _memberDisplayName(
  WidgetRef ref,
  _LiveChatMember member, {
  required List<EmergencyContact> planContacts,
  required List<EmergencyContact> temporaryContacts,
}) {
  if (member.fallbackName != null && member.fallbackName!.trim().isNotEmpty) {
    return member.fallbackName!.trim();
  }
  if (member.userId != null) {
    return ref
            .watch(publicUserProvider(UserId(member.userId!)))
            .valueOrNull
            ?.name
            .trim() ??
        'Member';
  }
  return 'Member';
}

class _MemberAvatar extends ConsumerWidget {
  const _MemberAvatar({
    super.key,
    required this.member,
    required this.size,
    required this.displayName,
    this.ringColor,
    this.elevated = false,
  });

  final _LiveChatMember member;
  final double size;
  final String displayName;
  final Color? ringColor;
  final bool elevated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = member.userId;
    final avatar = userId != null
        ? UserAvatar(userId: UserId(userId), size: size)
        : _ContactInitialAvatar(
            name: displayName,
            size: size,
            elevated: elevated,
          );

    if (ringColor == null) return avatar;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor!, width: 2),
      ),
      child: avatar,
    );
  }
}

class _ContactInitialAvatar extends StatelessWidget {
  const _ContactInitialAvatar({
    required this.name,
    required this.size,
    this.elevated = false,
  });

  final String name;
  final double size;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final background = _contactAvatarColor(name, brightness);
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

class _OverflowAvatar extends StatelessWidget {
  const _OverflowAvatar({
    required this.count,
    required this.size,
    required this.ringColor,
  });

  final int count;
  final double size;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).colorScheme.surfaceContainerHigh;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        '+$count',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: size * 0.32,
            ),
      ),
    );
  }
}


class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.messages,
    required this.currentUserId,
  });

  final List<EmergencyChatMessage> messages;
  final String? currentUserId;

  @override
  Widget build(BuildContext context) {
    final entries = _buildChatEntries(messages);

    if (entries.isEmpty) {
      return Center(
        child: Text(
          'No messages yet. Say hello to the group.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
        ),
      );
    }

    return ListView.builder(
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[entries.length - 1 - index];
        return switch (entry) {
          _DateEntry(:final label) => _DateSeparator(label: label),
          _MessageEntry(:final message) => _MessageBubble(
              message: message,
              isMine: message.senderId == currentUserId,
            ),
        };
      },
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
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surface
                .withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends ConsumerWidget {
  const _MessageBubble({
    required this.message,
    required this.isMine,
  });

  final EmergencyChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (message.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Text(
            message.body,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ),
      );
    }

    final timeLabel = DateFormat('h:mm a').format(message.createdAt);
    final incomingColor =
        Theme.of(context).colorScheme.surface.withValues(alpha: 0.85);
    const outgoingColor = Color(0xFF3B82F6);
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.72;

    if (isMine) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: IntrinsicWidth(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: outgoingColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    Text(
                      'You',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    if (message.isLocation)
                      _LocationMessage(
                        body: message.body,
                        onDarkBackground: true,
                      )
                    else
                      Text(
                        message.body,
                        style: const TextStyle(color: Colors.white),
                        softWrap: true,
                      ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        timeLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 10,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          UserAvatar(userId: UserId(message.senderId), size: 32),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxBubbleWidth),
            child: IntrinsicWidth(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: incomingColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(4),
                    bottomRight: Radius.circular(16),
                  ),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  Text(
                    message.senderName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.darkGreen,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  if (message.isLocation)
                    _LocationMessage(body: message.body)
                  else
                    Text(
                      message.body,
                      softWrap: true,
                    ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      timeLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                            fontSize: 10,
                          ),
                    ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  const _ChatInputBar({
    required this.showLocationButton,
    required this.textController,
    required this.isSending,
    required this.isSharingLocation,
    required this.onSend,
    required this.onShareLocation,
  });

  final bool showLocationButton;
  final TextEditingController textController;
  final bool isSending;
  final bool isSharingLocation;
  final VoidCallback onSend;
  final VoidCallback onShareLocation;

  @override
  Widget build(BuildContext context) {
    final fieldFill = Theme.of(context).colorScheme.surface.withValues(alpha: 0.85);
    final borderColor =
        Theme.of(context).colorScheme.outline.withValues(alpha: 0.25);

    return SizedBox(
      height: _kChatInputBarHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showLocationButton) ...[
            _LocationShareButton(
              isLoading: isSharingLocation,
              onPressed: onShareLocation,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: TextField(
              controller: textController,
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              expands: true,
              maxLines: null,
              minLines: null,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Message the group...',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                filled: true,
                fillColor: fieldFill,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outline
                        .withValues(alpha: 0.45),
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: borderColor),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _SendButton(
            isLoading: isSending,
            onPressed: onSend,
          ),
        ],
      ),
    );
  }
}

class _LocationShareButton extends StatelessWidget {
  const _LocationShareButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kChatSideButtonWidth,
      child: Material(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        color: AppTheme.darkGreen,
                        size: 16,
                      ),
                      Text(
                        'Location',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontSize: 9,
                                  height: 1.1,
                                  fontWeight: FontWeight.w500,
                                ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kChatSideButtonWidth,
      child: Material(
        color: AppTheme.emergencyHistoryColor,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _LocationMessage extends StatelessWidget {
  const _LocationMessage({
    required this.body,
    this.onDarkBackground = false,
  });

  final String body;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(body);
    final textColor = onDarkBackground ? Colors.white : null;
    final linkColor = onDarkBackground ? Colors.white : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on,
              size: 16,
              color: onDarkBackground ? Colors.white : Colors.red,
            ),
            const SizedBox(width: 4),
            Text('Shared location', style: TextStyle(color: textColor)),
          ],
        ),
        const SizedBox(height: 4),
        if (uri != null)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: linkColor,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () =>
                launchUrl(uri, mode: LaunchMode.externalApplication),
            child: const Text('Open in Maps'),
          )
        else
          Text(body, style: TextStyle(color: textColor)),
      ],
    );
  }
}
