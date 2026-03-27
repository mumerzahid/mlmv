import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';

class AddUpdateField extends StatelessWidget {
  const AddUpdateField({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        /// Camera
        Container(
          padding: EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.camera_alt_outlined),
        ),
        const SizedBox(width: 8),
        /// Text Field
        Expanded(
          child: CommonTextField(
            label: "",
            hint: context.l10n.emergency_add_update_hint,
            controller: TextEditingController(),
          ),
        ),
        const SizedBox(width: 8),
        /// Send Button
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CommonElevatedButton(
            verticalPadding: 14,
            label: context.l10n.emergency_send_button,
            backgroundColor: AppTheme.emergencyPlanColor,
            foregroundColor: Colors.black,
            borderRadius: 16,
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}
