import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class FeedbackDialog extends StatelessWidget {
  const FeedbackDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    InputBorder? underlineBorderStyle = theme.inputDecorationTheme.border;

    final TextEditingController feedbackController = TextEditingController();
    final TextEditingController emailController = TextEditingController();

    OutlineInputBorder outlineBorderStyle = OutlineInputBorder(
      borderSide: BorderSide(
        color: theme.colorScheme.outline,
        style: BorderStyle.solid,
      ),
    );

    return AlertDialog(
      surfaceTintColor: Colors.transparent,
      title: Text(
        context.l10n.feedback_share,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.feedback_blurb,
          ),
          const SizedBox(
            height: 16,
          ),
          TextField(
            controller: emailController,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              hintText: context.l10n.feedback_email_hint,
              border: underlineBorderStyle,
              enabledBorder: underlineBorderStyle,
              focusedBorder: underlineBorderStyle,
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          TextField(
            controller: feedbackController,
            decoration: InputDecoration(
              hintText: context.l10n.feedback_text_hint,
              border: outlineBorderStyle,
              enabledBorder: outlineBorderStyle,
              focusedBorder: outlineBorderStyle,
            ),
            maxLines: 4,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Semantics(
            label: context.l10n.cancel,
            child: ExcludeSemantics(
              child: Text(context.l10n.cancel),
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            () async {
              final id = await Sentry.captureMessage(
                feedbackController.text,
              );
              Sentry.captureFeedback(
                SentryFeedback(
                  associatedEventId: id,
                  message: feedbackController.text,
                  contactEmail:
                      emailController.text.call((p0) => p0.isEmpty ? null : p0),
                ),
              );
            }();
            Navigator.of(context).pop();
          },
          child: Semantics(
            label: context.l10n.submit,
            child: ExcludeSemantics(
              child: Text(context.l10n.submit),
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
