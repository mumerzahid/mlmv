import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class AccessibilityConfigButton extends StatelessWidget {
  const AccessibilityConfigButton({super.key});

  @override
  Widget build(BuildContext context) {
    onTap() {
      showDialog<void>(
        context: context,
        builder: (context) {
          return const AccessibilityConfigDialog();
        },
      );
    }

    return ButtonSemantics(
      onTap: onTap,
      label: context.l10n.accessibility_settings,
      child: TextButton(
        onPressed: onTap,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.font_download_outlined),
            Icon(Icons.settings_accessibility),
            Icon(Icons.contrast),
          ],
        ),
      ),
    );
  }
}

class AccessibilityConfigDialog extends StatelessWidget {
  const AccessibilityConfigDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: EdgeInsets.only(
        left: MediaQuery.of(context).size.width > 864 ? 96 : 0,
      ),
      surfaceTintColor: Colors.transparent,
      title: Align(
        alignment: Alignment.center,
        child: Text(context.l10n.accessibility_settings),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 16,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.theme,
              ),
              const ThemeDropDownButton(),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.contrast,
              ),
              const ContrastDropDownButton(),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.font_size,
              ),
              const FontSizeDropDownButton(),
            ],
          ),
          const SizedBox(
            height: 16,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Semantics(
            label: context.l10n.ok,
            child: ExcludeSemantics(
              child: Text(context.l10n.ok),
            ),
          ),
        ),
      ],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
    );
  }
}
