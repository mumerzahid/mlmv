import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/pages/emergency/info_select_field.dart';
import 'package:peer_support_mlmv/pages/emergency/info_text_field.dart';

class ContactForm extends HookWidget {
  final bool showRelationField;
  final VoidCallback? onCancel;
  final void Function(Map<String, String>)? onSave;

  const ContactForm({
    super.key, 
    this.showRelationField = true,
    this.onCancel,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final nameController = useTextEditingController();
    final emailController = useTextEditingController();
    final phoneController = useTextEditingController();
    final relationController = useTextEditingController();

    return Form(
      key: formKey,
      child: Column(
        children: [
          InfoTextField(
            label: "", 
            hint: "Name", 
            controller: nameController,
            validator: (String? val) => (val == null || val.isEmpty) ? "Name is required" : null,
          ),
          if (showRelationField)
          InfoSelectField(
            label: "",
            hint: "Contact Type",
            modalTitle: "Select Contact Type",
            options: const ["Friend", "Family", "Partner", "Neighbour", "Caregiver", "Colleague", "Other"],
            onChanged: (String val) => relationController.text = val,
            controller: relationController,
          ),
        InfoTextField(label: "", hint: "Email", controller: emailController),
        InfoTextField(label: "", hint: "Phone", controller: phoneController,
          validator: (String? val) => (val == null || val.isEmpty) ? "Phone is required" : null,
        ),
        if (onCancel != null || onSave != null) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onCancel != null)
                TextButton(
                  onPressed: onCancel,
                  child: const Text('Cancel'),
                ),
              if (onCancel != null && onSave != null) const SizedBox(width: 8),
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
                      nameController.clear();
                      relationController.clear();
                      emailController.clear();
                      phoneController.clear();
                    }
                  },
                  child: const Text('Save and add another'),
                ),
            ],
          ),
        ],
      ],
    ),
  );
  }
}
