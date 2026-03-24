import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';

class InfoSelectField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final void Function(String) onChanged;
  final TextInputAction textInputAction;
  final List<String> options;
  final String? modalTitle;

  const InfoSelectField({
    super.key,
    this.textInputAction = TextInputAction.done,
    required this.label,
    required this.hint,
    required this.onChanged,
    required this.controller,
    required this.options,
    this.modalTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) ...[
            ExcludeSemantics(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Semantics(
            label: context.l10n.emergency_select_label(label),
            button: true,
            child: InkWell(
              onTap: () => _showOptionPicker(context),
              borderRadius: BorderRadius.circular(12),
              child: IgnorePointer(
                child: Semantics(
                  label: label,
                  child: TextField(
                    textInputAction: textInputAction,
                    controller: controller,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      hintText: hint,
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      suffixIcon: const Icon(Icons.keyboard_arrow_down, size: 20),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.outline.withValues(alpha: 0.3),
                          width: 1.17,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 1.17,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(width: 1.17),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOptionPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            children: [
              if (label.isNotEmpty || modalTitle != null) ...[
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    modalTitle ?? label,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const Divider(),
              ],
              Expanded(
                child: ListView.builder(
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    return ListTile(
                      title: Text(option),
                      onTap: () {
                        onChanged(option);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}