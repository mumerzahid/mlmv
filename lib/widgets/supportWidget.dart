import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/widgets/feedbackDialog.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportButton extends StatelessWidget {
  const SupportButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return Semantics(
      label: context.l10n.support_find,
      onTapHint: context.l10n.support_hint,
      excludeSemantics: true,
      button: true,
      onTap: () => _onButtonPressed(context),
      child: isLargeScreen
          ? SizedBox(
              height: 48,
              child: FloatingActionButton.extended(
                // shape: RoundedRectangleBorder(
                //   borderRadius: BorderRadius.circular(12),
                //   side: BorderSide(color: theme.colorScheme.outline),
                // ),
                // elevation: 0,
                hoverColor: theme.colorScheme.shadow,
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
                heroTag: null,
                onPressed: () => _onButtonPressed(context),
                tooltip: context.l10n.support_more,
                label: Text(
                  context.l10n.support,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                icon: const Icon(Icons.help),
              ),
            )
          : SizedBox(
              width: 48,
              height: 48,
              child: FloatingActionButton(
                // elevation: 0,
                hoverColor: theme.colorScheme.shadow,
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
                heroTag: null,
                onPressed: () => _onButtonPressed(context),
                tooltip: context.l10n.support_more,
                child: const Icon(Icons.help),
              ),
            ),
    );
  }

  void _onButtonPressed(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final Offset buttonPosition = button.localToGlobal(Offset.zero);

    final RelativeRect position = RelativeRect.fromLTRB(
      buttonPosition.dx,
      buttonPosition.dy - button.size.height * 2,
      overlay.size.width - buttonPosition.dx - button.size.width,
      overlay.size.height - buttonPosition.dy,
    );

    showMenu<Widget>(
      context: context,
      position: position,
      items: [
        PopupMenuItem<Widget>(
          onTap: () async {
            Navigator.pop(context);
            const phoneNumber = '0800 896 004';
            final Uri launchUri = Uri(
              scheme: 'tel',
              path: phoneNumber,
            );
            if (await canLaunchUrl(launchUri)) {
              await launchUrl(launchUri);
            }
          },
          child: Semantics(
            label: context.l10n.support_call,
            onTapHint: context.l10n.support_call_semantics,
            child: Row(
              children: [
                const Icon(Icons.phone),
                const SizedBox(width: 16),
                Text(
                  context.l10n.support_call,
                ),
              ],
            ),
          ),
        ),
        PopupMenuItem<Widget>(
          onTap: () {
            showDialog<void>(
              barrierDismissible: false,
              context: context,
              builder: (context) => const FeedbackDialog(),
            );
          },
          child: Semantics(
            label: context.l10n.feedback_submit,
            onTapHint: context.l10n.feedback_submit_hint,
            child: Row(
              children: [
                const Icon(Icons.feedback),
                const SizedBox(width: 16),
                Text(
                  context.l10n.feedback,
                ),
              ],
            ),
          ),
        ),
        PopupMenuItem<Widget>(
          onTap: () {
            context.pushTyped(NamedRoute.emergency);
          },
          child: Semantics(
            label: context.l10n.support_emergency,
            onTapHint: context.l10n.support_emergency_semantics,
            child: Row(
              children: [
                const Icon(Icons.emergency),
                const SizedBox(width: 16),
                Text(
                  context.l10n.support_emergency,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
