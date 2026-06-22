import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/contact_form.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';

class EmergencyContactsSection extends HookConsumerWidget {
  const EmergencyContactsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAddingContact = useState(false);
    final editingIndex = useState<int?>(null);
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    final emergencyContacts = emergencyPlan.contacts;



    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.emergency_contacts_title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (!isAddingContact.value)
                CommonElevatedButton(
                  label: context.l10n.emergency_contact_add_button,
                  backgroundColor: AppTheme.emergencyPlanColor,
                  foregroundColor: Colors.black,
                  borderRadius: 12,
                  onPressed: () {
                    isAddingContact.value = true;
                    editingIndex.value = null;
                  },
                ),

            ],
          ),
          if (emergencyContacts.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...emergencyContacts.asMap().entries.map((entry) {
              final index = entry.key;
              final contact = entry.value;

              if (editingIndex.value == index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ContactForm(
                    initialValues: {
                      'name': contact.name,
                      'relation': contact.relation,
                      'email': contact.email,
                      'phone': contact.phone,
                    },
                    onCancel: () => editingIndex.value = null,
                    onSave: (contactMap) {
                      final updatedContact = EmergencyContact(
                        name: contactMap['name'] ?? '',
                        relation: contactMap['relation'] ?? '',
                        email: contactMap['email'] ?? '',
                        phone: contactMap['phone'] ?? '',
                      );
                      ref
                          .read(emergencyPlanStateProvider.notifier)
                          .updateContact(index, updatedContact);
                      editingIndex.value = null;
                    },
                  ),
                );
              }

              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(contact.name),
                subtitle: Text(
                  '${contact.relation}${contact.phone.isNotEmpty ? ' • ${contact.phone}' : ''}${contact.email.isNotEmpty ? ' • ${contact.email}' : ''}',
                ),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: "Edit emergency contact",
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        editingIndex.value = index;
                        isAddingContact.value = false;
                      },
                    ),
                    IconButton(
                      tooltip: context.l10n.emergency_contact_delete_tooltip,
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        ref
                            .read(emergencyPlanStateProvider.notifier)
                            .removeContact(contact);
                      },
                    ),
                  ],
                ),
              );
            }),

          ],
          if (isAddingContact.value) ...[
            const SizedBox(height: 16),
            ContactForm(
              onCancel: () {
                isAddingContact.value = false;
              },
              onSave: (contactMap) {
                final newContact = EmergencyContact(
                  name: contactMap['name'] ?? '',
                  relation: contactMap['relation'] ?? '',
                  email: contactMap['email'] ?? '',
                  phone: contactMap['phone'] ?? '',
                );
                ref
                    .read(emergencyPlanStateProvider.notifier)
                    .addContact(newContact);
                // Keep the form open for 'Save and add another'
              },
            ),
          ],
        ],
      ),
    );
  }
}
