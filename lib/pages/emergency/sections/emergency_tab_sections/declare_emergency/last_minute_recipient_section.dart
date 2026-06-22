import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/contact_form.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_contact.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class LastMinuteRecipientSection extends HookConsumerWidget {
  const LastMinuteRecipientSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(emergencyPlanStateProvider.notifier);
    final tempContacts = ref.watch(
        emergencyPlanStateProvider.select((state) => state.temporaryContacts),);
    final isAddingTempContact = useState(false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "LAST MINUTE RECIPIENT",
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        if (tempContacts.isNotEmpty) ...[
          ...tempContacts.map(
                (contact) => ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(contact.name),
              subtitle: Text(
                '${contact.relation} • ${contact.phone}${contact.email.isNotEmpty ? ' • ${contact.email}' : ''}',
              ),
              trailing: IconButton(
                tooltip: "Remove temporary contact",
                icon: const Icon(Icons.remove_circle, color: Colors.red),
                onPressed: () =>
                    notifier.removeTemporaryContact(contact: contact),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],

        if (isAddingTempContact.value)
          ContactForm(
            onCancel: () => isAddingTempContact.value = false,
            onSave: (contactMap) {
              notifier.addTemporaryContact(
                contact: EmergencyContact(
                  name: contactMap['name'] ?? '',
                  relation: contactMap['relation'] ?? '',
                  email: contactMap['email'] ?? '',
                  phone: contactMap['phone'] ?? '',
                ),
              );
              isAddingTempContact.value = false;
            },
          )
        else
          InkWell(
            onTap: () => isAddingTempContact.value = true,
            child: SizedBox(
              height: 48,
              child: Text(
                "+ Add Temporary Contact",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.emergencyPlanColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
