import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';

class EmergencyLiveChatSection extends HookConsumerWidget {
  const EmergencyLiveChatSection({
    super.key,
    required this.sessionId,
  });

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messagesAsync = ref.watch(emergencyChatMessagesProvider(sessionId));
    final currentUserId = ref.watch(currentUserIdProvider).valueOrNull;
    final textController = useTextEditingController();
    final isSending = useState(false);
    final scrollController = useScrollController();

    void scrollToBottom() {
      if (!scrollController.hasClients) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    }

    ref.listen(emergencyChatMessagesProvider(sessionId), (_, next) {
      if (next.hasValue) scrollToBottom();
    });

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
                'Could not send message. Run the emergency group chat SQL '
                'migration in Supabase (emergency_messages table).',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } finally {
        isSending.value = false;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Live group chat',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'You and your supporters can coordinate here in real time. '
          'Emergency contacts without the app still receive SMS/email alerts.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Container(
          height: 280,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: messagesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Could not load chat. Apply the Supabase migration for emergency_messages.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
            data: (messages) => ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) => _MessageBubble(
                message: messages[index],
                isMine: messages[index].senderId == currentUserId?.value,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CommonTextField(
                label: '',
                hint: 'Message the group…',
                controller: textController,
              ),
            ),
            const SizedBox(width: 8),
            CommonElevatedButton(
              label: 'Send',
              verticalPadding: 14,
              backgroundColor: AppTheme.emergencyPlanColor,
              foregroundColor: Colors.black,
              borderRadius: 16,
              isLoading: isSending.value,
              onPressed: onSend,
            ),
          ],
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMine,
  });

  final EmergencyChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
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

    final alignment = isMine ? Alignment.centerRight : Alignment.centerLeft;
    final bg = isMine
        ? AppTheme.emergencyPlanColor.withValues(alpha: 0.35)
        : Theme.of(context).colorScheme.surfaceContainerHighest;

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMine)
              Text(
                message.senderName,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            Text(message.body),
          ],
        ),
      ),
    );
  }
}
