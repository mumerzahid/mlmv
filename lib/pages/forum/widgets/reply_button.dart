import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/auth/QuickAuthWidget.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class ReplyData {
  final String id;
  final ContentType type;

  const ReplyData(this.id, this.type);
}

final activeReplyProvider = StateProvider<ReplyData?>((ref) => null);

class ReplyButton extends ConsumerWidget {
  final String contentId;
  final ContentType contentType;
  final bool isReplying;
  final TextEditingController? replyController;
  final void Function(String) onSubmitReply;
  final Widget? replyForm;

  const ReplyButton({
    super.key,
    required this.contentId,
    required this.contentType,
    required this.isReplying,
    this.replyController,
    required this.onSubmitReply,
    this.replyForm,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void handleReply() {
      showQuickAuthDialogOrElse(
        context,
        ref,
        () {
          if (isReplying) {
            ref.read(activeReplyProvider.notifier).state = null;
            replyController?.clear();
          } else {
            ref.read(activeReplyProvider.notifier).state =
                ReplyData(contentId, contentType);
          }
        },
        action: context.l10n.reply_action,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: ButtonSemantics(
        label: isReplying
            ? context.l10n.reply_button_cancel_label
            : context.l10n.reply_button_label,
        action: isReplying
            ? context.l10n.reply_button_cancel_action
            : context.l10n.reply_button_action,
        onTap: handleReply,
        child: SizedBox(
          width: 32,
          height: 32,
          child: IconButton(
            icon: Icon(
              isReplying ? Icons.cancel_outlined : Icons.reply,
              color: context.theme.colorScheme.onTertiary,
            ),
            onPressed: handleReply,
            splashRadius: 18,
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}
