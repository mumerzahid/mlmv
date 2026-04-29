import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_select_field.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';

class ContactForm extends HookWidget {
  final bool showRelationField;
  final VoidCallback? onCancel;
  final void Function(Map<String, String>)? onSave;
  final Map<String, String>? initialValues;

  const ContactForm({
    super.key,
    this.showRelationField = true,
    this.onCancel,
    this.onSave,
    this.initialValues,
  });

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final nameController =
        useTextEditingController(text: initialValues?['name']);
    final emailController =
        useTextEditingController(text: initialValues?['email']);
    final phoneController =
        useTextEditingController(text: initialValues?['phone']);
    final relationController =
        useTextEditingController(text: initialValues?['relation']);

    final contactTypeOptions = [
      context.l10n.emergency_contact_type_friend,
      context.l10n.emergency_contact_type_family,
      context.l10n.emergency_contact_type_partner,
      context.l10n.emergency_contact_type_neighbour,
      context.l10n.emergency_contact_type_caregiver,
      context.l10n.emergency_contact_type_colleague,
      context.l10n.emergency_contact_type_other,
    ];

    return Form(
      key: formKey,
      child: Column(
        children: [
          CommonTextField(
            label: "",
            hint: context.l10n.emergency_contact_name_hint,
            controller: nameController,
            validator: (String? val) => (val == null || val.isEmpty)
                ? context.l10n.emergency_contact_name_required
                : null,
            textInputAction: TextInputAction.next,
          ),
          if (showRelationField)
            InfoSelectField(
              label: "",
              hint: context.l10n.emergency_contact_type_hint,
              modalTitle: context.l10n.emergency_contact_type_modal_title,
              options: contactTypeOptions,
              onChanged: (String val) => relationController.text = val,
              controller: relationController,
            ),
          CommonTextField(
            label: "",
            hint: context.l10n.emergency_contact_email_hint,
            controller: emailController,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            validator: (String? val) {
              if (val == null || val.isEmpty) {
                return context.l10n.emergency_contact_email_required;
              }
              if (!RegExp(
                r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
              ).hasMatch(val)) {
                return context.l10n.emergency_contact_email_invalid;
              }
              return null;
            },
          ),
          CommonTextField(
            label: "",
            hint: context.l10n.emergency_contact_phone_hint,
            controller: phoneController,
            validator: (String? val) => (val == null || val.isEmpty)
                ? context.l10n.emergency_contact_phone_required
                : null,
          ),
          if (onCancel != null || onSave != null) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onCancel != null)
                  TextButton(
                    onPressed: onCancel,
                    child: Text(context.l10n.cancel),
                  ),
                if (onCancel != null && onSave != null)
                  const SizedBox(width: 8),
                if (onSave != null)
                  ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        onSave!({
                          'name': nameController.text,
                          'relation': relationController.text,
                          'email': emailController.text,
                          'phone': phoneController.text,
                        });
                        if (initialValues == null) {
                          nameController.clear();
                          relationController.clear();
                          emailController.clear();
                          phoneController.clear();
                        }

                      }
                    },
                    child: Text(initialValues != null
                        ? context.l10n.submit
                        : context.l10n.emergency_contact_save_add_another,),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
