import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/pages/forum/model/post.dart';
import 'package:peer_support_mlmv/pages/forum/model/response.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/showcase_wrapper.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/vote_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/reply_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/delete_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/edit_button.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/user.dart';

class ActionBar extends ConsumerWidget {
  final Content content;
  final bool isReplying;
  final TextEditingController? replyController;
  final void Function(String) onSubmitReply;
  final void Function(Vote) onVote;
  final EdgeInsets padding;
  final bool isEditing;
  final TextEditingController? editController;

  const ActionBar({
    super.key,
    required this.content,
    required this.isReplying,
    this.replyController,
    required this.onSubmitReply,
    required this.onVote,
    required this.padding,
    this.isEditing = false,
    this.editController,
  });

  ContentType get contentType => switch (content) {
        Post() => ContentType.post,
        Response() => ContentType.response,
        _ => throw ArgumentError('Unsupported content type'),
      };

  String? get postId => switch (content) {
        Response(parentPostId: final id) => id,
        _ => null,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider).value;
    final isMyContent = content.authorId == currentUserId;
    final isMod = ref.watch(currentUserIsModProvider).value ?? false;
    final isAdmin = ref.watch(currentUserIsAdminProvider).value ?? false;

    // Get the author's user data to check if they're a moderator or admin
    final authorUser =
        ref.watch(publicUserProvider(content.authorId)).valueOrNull;
    final authorIsMod = authorUser?.is_mod == true;
    final authorIsAdmin = authorUser?.is_admin == true;

    // Check if content was edited by someone other than the author
    final editedByOther = content.editedByUserId != null &&
        content.editedByUserId != content.authorId;

    // Fetch editor user data if edited by someone else
    final editorUserAsync = editedByOther
        ? ref.watch(publicUserProvider(content.editedByUserId!))
        : null;

    final editorUser = editorUserAsync?.valueOrNull;
    // Only set flags if we have loaded data (not loading, not error)
    final editedByMod =
        editorUserAsync?.hasValue == true && editorUser?.is_mod == true;
    final editedByAdmin =
        editorUserAsync?.hasValue == true && editorUser?.is_admin == true;

    // Access control rules:
    // 1. Regular users can only edit their own content if NOT edited by mod/admin
    // 2. Mods can edit their own content + non-mod/non-admin content, UNLESS edited by admin
    // 3. Admins can edit everything
    bool canModerate;

    if (isAdmin) {
      // Admins can edit everything
      canModerate = true;
    } else if (isMod) {
      // Mods can edit if:
      // - It's their own content AND NOT edited by admin
      // - It's someone else's content (not mod/admin) AND NOT edited by admin
      if (isMyContent) {
        canModerate = !editedByAdmin;
      } else {
        canModerate = !authorIsMod && !authorIsAdmin && !editedByAdmin;
      }
    } else {
      // Regular users can only edit their own content if NOT edited by mod or admin
      // If data is still loading or we can't verify who edited it, deny access for safety
      if (editedByOther && (!editorUserAsync!.hasValue)) {
        canModerate =
            false; // Deny while loading or if we can't verify the editor's role
      } else {
        canModerate = isMyContent && !editedByMod && !editedByAdmin;
      }
    }

    final voteButton = VoteButton(
      content: content,
      onVote: onVote,
    );

    final replyButton = ReplyButton(
      contentId: content.id,
      contentType: contentType,
      isReplying: isReplying,
      replyController: replyController,
      onSubmitReply: onSubmitReply,
    );

    final deleteButton = DeleteButton(
      content: content,
      contentType: contentType,
      postId: postId,
    );

    final editButton = EditButton(
      contentId: content.id,
      contentType: contentType,
      isEditing: isEditing,
      editController: editController,
    );

    return Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          content.id == 'onboarding-post'
              ? wrapWithShowcase(
                  context: context,
                  showcaseKey: votingKey,
                  title: 'Voting System',
                  description: 'Help our community identify quality content',
                  targetShapeBorder: const CircleBorder(),
                  child: voteButton,
                )
              : voteButton,
          content.id == 'onboarding-post'
              ? wrapWithShowcase(
                  context: context,
                  showcaseKey: replyButtonKey,
                  title: 'Reply',
                  description: 'Respond to this post',
                  targetShapeBorder: const CircleBorder(),
                  child: replyButton,
                )
              : replyButton,
          if (canModerate) ...[
            editButton,
          ],
          if (content.id == 'onboarding-post')
            wrapWithShowcase(
              context: context,
              showcaseKey: deleteButtonKey,
              title: 'Delete',
              description: 'Remove your post',
              targetShapeBorder: const CircleBorder(),
              child: deleteButton,
            )
          else if (canModerate ||
              content.id == 'onboarding-response' ||
              content.id == 'onboarding-nested-response')
            deleteButton,
        ],
      ),
    );
  }
}
