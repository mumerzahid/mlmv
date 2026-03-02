import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/content_components.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class DeleteButton extends ConsumerWidget {
  final Content content;
  final String? postId;
  final ContentType contentType;

  const DeleteButton({
    super.key,
    required this.content,
    this.postId,
    required this.contentType,
  }) : assert(
          contentType == ContentType.post || postId != null,
          'postId is required for response deletion',
        );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> handleDelete() async {
      final shouldDelete = await ContentComponents.showDeleteDialog(
        context: context,
        content: content,
      );

      if (shouldDelete != true || !context.mounted) return;

      try {
        if (contentType == ContentType.post) {
          await ref.read(forumProvider.notifier).deletePost(content.id);
        } else {
          await ref
              .read(forumProvider.notifier)
              .deleteResponse(content.id, postId!);
        }

        if (!context.mounted) return;
        ContentComponents.showDeleteResultSnackbar(
          context: context,
          content: content,
          success: true,
        );
      } catch (e) {
        if (!context.mounted) return;
        ContentComponents.showDeleteResultSnackbar(
          context: context,
          content: content,
          success: false,
          errorMessage: e.toString(),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: ButtonSemantics(
        label: contentType == ContentType.post
            ? context.l10n.delete_post_label
            : context.l10n.delete_response_label,
        action: context.l10n.delete_action,
        onTap: handleDelete,
        child: SizedBox(
          width: 32,
          height: 32,
          child: IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: context.theme.colorScheme.onTertiary,
            ),
            onPressed: handleDelete,
            splashRadius: 18,
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}
