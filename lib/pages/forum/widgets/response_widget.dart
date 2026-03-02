import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/pages/forum/model/response.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/action_bar.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/hoverable_link_text.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/post_widget.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/responsive_thread_extension.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/thread_lines.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/reply_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/edit_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/content_components.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/content_input_field.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/auth.dart';

class ResponseId {
  final String id;
  const ResponseId(this.id);

  @override
  String toString() => id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ResponseId && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class ResponseWidget extends HookConsumerWidget {
  final Response response;
  final int depth;
  final bool isLastResponse;
  final List<bool> ancestorIsLastResponse;
  final String postId;

  const ResponseWidget({
    super.key,
    required this.response,
    required this.depth,
    required this.isLastResponse,
    required this.ancestorIsLastResponse,
    required this.postId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeReply = ref.watch(activeReplyProvider);
    final isReplying = activeReply?.id == response.id &&
        activeReply?.type == ContentType.response;
    final replyController = useTextEditingController();

    final activeEdit = ref.watch(activeEditProvider);
    final isEditing = activeEdit?.id == response.id &&
        activeEdit?.type == ContentType.response;
    final editController = useTextEditingController(text: response.content);

    final isMyResponse =
        response.authorId == ref.watch(currentUserIdProvider).value;

    // Check if the next depth level is allowed
    final childrenDepth = depth + 1;

    // Create input for effective expansion state
    final input = ResponseDisplayInput(
      responseId: response.id,
      childrenDepth: childrenDepth,
      availableWidth: MediaQuery.of(context).size.width,
    );

    final effectiveExpansion = ref.watch(effectiveExpansionProvider(input));

    final desiredExpansion = ref
        .read(desiredResponseExpansionProvider)
        .isResponseExpanded(response.id);

    final isInShowcase = postId == 'onboarding-post';

    void toggleExpansion() {
      // If children's depth exceeds max allowed, navigate to dedicated page
      if (desiredExpansion && !effectiveExpansion) {
        _navigateToResponsePage(context);
        return;
      }

      // Use the forum notifier to handle expansion toggling and data loading
      ref.read(forumProvider.notifier).toggleResponseExpansion(
            response.id,
            postId,
            ref,
          );
    }

    void submitReply() {
      if (replyController.text.isNotEmpty) {
        ref.read(forumProvider.notifier).createResponse(
              content: replyController.text,
              postId: postId,
              parentResponseId: response.id,
            );
        replyController.clear();
        ref.read(activeReplyProvider.notifier).state = null;
        if (!effectiveExpansion) toggleExpansion();
      }
    }

    return Stack(
      children: [
        // Only render thread lines if depth > 0
        if (depth > 0)
          ...ThreadLineRenderer.buildVerticalLines(
            context,
            depth,
            ancestorIsLastResponse,
            isLastResponse,
          ),
        if (depth > 0) ThreadLineRenderer.buildIndentLine(context, depth),
        _buildResponseContent(
          context,
          isReplying,
          replyController,
          submitReply,
          toggleExpansion,
          ref,
          isMyResponse,
          effectiveExpansion,
          isInShowcase,
          isEditing,
          editController,
        ),
      ],
    );
  }

  Widget _buildResponseContent(
    BuildContext context,
    bool isReplying,
    TextEditingController replyController,
    VoidCallback submitReply,
    VoidCallback toggleExpansion,
    WidgetRef ref,
    bool isMyResponse,
    bool effectiveExpansion,
    bool isInShowcase,
    bool isEditing,
    TextEditingController editController,
  ) {
    return Padding(
      padding: EdgeInsets.only(
        left: depth * 32.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              if (response.hasChildren)
                ThreadLineRenderer.buildChildrenLine(context),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: ThreadLineRenderer.contentOffset),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ContentComponents.buildAuthorInfo(
                          context: context,
                          ref: ref,
                          content: response,
                          avatarSize: ThreadLineRenderer.avatarSize,
                        ),
                        if (isEditing)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: ThreadLineRenderer.avatarSize + 8,
                              right: 8,
                              top: 4,
                              bottom: 4,
                            ),
                            child: ContentInputField(
                              context: context,
                              controller: editController,
                              mode: InputMode.edit,
                              onSubmit: () {
                                if (editController.text.trim().isNotEmpty) {
                                  ref.read(forumProvider.notifier).editResponse(
                                        responseId: response.id,
                                        postId: postId,
                                        content: editController.text.trim(),
                                      );
                                  ref.read(activeEditProvider.notifier).state =
                                      null;
                                }
                              },
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.only(
                              left: ThreadLineRenderer.avatarSize + 8,
                              bottom: 4,
                            ),
                            child: SelectionArea(
                              child: HoverableLinkText(
                                text: response.content,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.color
                                          ?.withOpacity(0.8),
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 32,
            child: Row(
              children: [
                response.hasChildren
                    ? ThreadLineRenderer.buildToggleRepliesButton(
                        context,
                        ref: isInShowcase ? ref : null,
                        isEffectivelyExpanded: effectiveExpansion,
                        response: response,
                        onToggle: toggleExpansion,
                        isReplying: isReplying,
                        isInShowcase: isInShowcase,
                      )
                    : const SizedBox(width: 32),
                ActionBar(
                  content: response,
                  isReplying: isReplying,
                  replyController: replyController,
                  onSubmitReply: (content) {
                    ref.read(forumProvider.notifier).createResponse(
                          content: content,
                          postId: postId,
                          parentResponseId: response.id,
                        );
                  },
                  onVote: (upvote) {
                    ref
                        .read(forumProvider.notifier)
                        .voteOnResponse(response.id, postId, upvote);
                  },
                  padding: EdgeInsets.zero,
                  isEditing: isEditing,
                  editController: editController,
                ),
              ],
            ),
          ),
          if (isReplying)
            Padding(
              padding: const EdgeInsets.only(
                left: ThreadLineRenderer.avatarSize + 8,
                right: 8,
                top: 4,
                bottom: 4,
              ),
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  return true;
                },
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                    physics: const ClampingScrollPhysics(),
                  ),
                  child: ContentInputField(
                    context: context,
                    controller: replyController,
                    mode: InputMode.reply,
                    onSubmit: submitReply,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _navigateToResponsePage(BuildContext context) {
    context.goNamed(
      NamedRoute.response.name,
      pathParameters: {
        ...PostIdParam(PostId(postId)).toParams(),
        ...ResponseIdParam(ResponseId(response.id)).toParams(),
      },
    );
  }
}
