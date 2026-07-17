import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/sms_or_email_selection_widget.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_live_chat_contacts.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class LiveChatContactSection extends ConsumerWidget {
  const LiveChatContactSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(emergencyPlanStateProvider);
    final notifier = ref.read(emergencyPlanStateProvider.notifier);
    final enableLiveChat = state.enableLiveChat;
    final includePlan = state.liveChatIncludePlanContacts;
    final includeTemporary = state.liveChatIncludeTemporaryContacts;
    final planCount = state.plan.contacts.length;
    final temporaryCount = state.temporaryContacts.length;
    final selectedContacts = selectedLiveChatContacts(state);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SmsOrEmailSelectionWidget(
          text: 'LIVE CHAT',
          semanticLabel: 'Enable live chat with emergency contacts',
          value: enableLiveChat,
          onChanged: (val) {
            final enabled = val ?? false;
            notifier.toggleLiveChat(value: enabled);
          },
        ),
        if (enableLiveChat) ...[
          const SizedBox(height: 12),
          _ContactGroupCheckbox(
            label: 'Plan contacts',
            subtitle: planCount == 0
                ? 'No plan contacts saved yet'
                : '$planCount contact${planCount == 1 ? '' : 's'} on your plan',
            value: includePlan,
            enabled: planCount > 0,
            onChanged: (value) =>
                notifier.toggleLiveChatPlanContacts(value: value ?? false),
          ),
          const SizedBox(height: 8),
          _ContactGroupCheckbox(
            label: 'Temporary contacts',
            subtitle: temporaryCount == 0
                ? 'Add temporary contacts below if needed'
                : '$temporaryCount temporary contact${temporaryCount == 1 ? '' : 's'}',
            value: includeTemporary,
            enabled: temporaryCount > 0,
            onChanged: (value) =>
                notifier.toggleLiveChatTemporaryContacts(value: value ?? false),
          ),
          if (!includePlan && !includeTemporary) ...[
            const SizedBox(height: 8),
            Text(
              'Select at least one contact group for live chat.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.orange.shade800,
                  ),
            ),
          ] else if (selectedContacts.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'The selected group has no contacts yet.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.orange.shade800,
                  ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              '${selectedContacts.length} contact${selectedContacts.length == 1 ? '' : 's'} '
              'will receive a live chat invite'
              '${state.sendSms || state.sendEmail ? ' in SMS/email when alerts are sent' : ''}.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              selectedContacts.map((c) => c.name).join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ],
    );
  }
}

class _ContactGroupCheckbox extends StatelessWidget {
  const _ContactGroupCheckbox({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppTheme.emergencyPlanColor.withValues(alpha: 0.05),
          border: Border.all(
            color: AppTheme.emergencyPlanColor.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Checkbox(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeColor: AppTheme.emergencyPlanColor,
            ),
          ],
        ),
      ),
    );
  }
}
