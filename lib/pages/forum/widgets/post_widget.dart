// post_widget.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/state/post_expansion.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/pages/forum/model/post.dart';
import 'package:peer_support_mlmv/pages/forum/model/response.dart';
import 'package:peer_support_mlmv/pages/forum/state/onboarding_provider.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/action_bar.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/content_components.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/hoverable_link_text.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/refresh_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/reply_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/edit_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/content_input_field.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/response_widget.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/responsive_thread_extension.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/showcase_wrapper.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/thread_lines.dart';
import 'package:peer_support_mlmv/pages/profile/profile_tags_categorised.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:url_launcher/url_launcher.dart';

const Duration kAnimationDuration = Duration(milliseconds: 250);

/// Represents a post ID for navigation and identification
class PostId {
  final String id;
  const PostId(this.id);

  @override
  String toString() => id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PostId && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class PostWidget extends HookConsumerWidget {
  final String postId;
  final bool isFullPage;
  final bool isOnboarding;
  final String? focusedResponseId;

  const PostWidget({
    super.key,
    required this.postId,
    this.isFullPage = false,
    this.isOnboarding = false,
    this.focusedResponseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = !isOnboarding
        ? ref.watch(postProvider(postId))
        : ref.watch(onboardingPostProvider);
    final activeReply = ref.watch(activeReplyProvider);
    final isReplyingToPost =
        activeReply?.id == postId && activeReply?.type == ContentType.post;
    final replyController = useTextEditingController();

    final activeEdit = ref.watch(activeEditProvider);
    final isEditingPost =
        activeEdit?.id == postId && activeEdit?.type == ContentType.post;
    final editController = useTextEditingController(text: post.content);

    useAutomaticKeepAlive(wantKeepAlive: true);

    // Ensure focused response is loaded if needed
    useEffect(
      () {
        if (focusedResponseId != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref
                .read(responseFocusControllerProvider.notifier)
                .ensureFocusedResponseLoaded(post.comments, focusedResponseId!);
          });
        }
        return null;
      },
      [focusedResponseId],
    );

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostContent(
            post: post,
            postId: postId,
            isFullPage: isFullPage,
            isEditing: isEditingPost,
            editController: editController,
            ref: ref,
          ),
          ActionBar(
            content: post,
            isReplying: isReplyingToPost,
            replyController: replyController,
            onSubmitReply: (content) {
              ref.read(forumProvider.notifier).createResponse(
                    content: content,
                    postId: postId,
                  );
            },
            onVote: (upvote) {
              ref.read(forumProvider.notifier).voteOnPost(postId, upvote);
            },
            padding: const EdgeInsets.only(left: 16.0),
            isEditing: isEditingPost,
            editController: editController,
          ),
          if (isReplyingToPost)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: ContentInputField(
                context: context,
                controller: replyController,
                mode: InputMode.comment,
                onSubmit: () {
                  if (replyController.text.isNotEmpty) {
                    ref.read(forumProvider.notifier).createResponse(
                          content: replyController.text,
                          postId: postId,
                        );
                    replyController.clear();
                    ref.read(activeReplyProvider.notifier).state = null;
                  }
                },
              ),
            ),
          CommentsSection(
            post: post,
            postId: postId,
            isFullPage: isFullPage,
            focusedResponseId: focusedResponseId,
          ),
        ],
      ),
    );
  }
}

/// Displays the post content with optional navigation capability
class PostContent extends ConsumerWidget {
  final Post post;
  final String postId;
  final bool isFullPage;
  final bool isEditing;
  final TextEditingController? editController;
  final WidgetRef ref;

  const PostContent({
    super.key,
    required this.post,
    required this.postId,
    required this.isFullPage,
    required this.isEditing,
    this.editController,
    required this.ref,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Create the content to display
    final content = _buildPostContent(context, ref);

    if (!isFullPage) {
      return InkWell(
        // mouseCursor: SystemMouseCursors.text,
        onTap: () => _navigateToPostPage(context, postId),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: content,
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: content,
      );
    }
  }

  Widget _buildPostContent(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PostHeaderRow(post: post),
        const SizedBox(height: 8),
        SelectionArea(
          child: Text(
            post.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        const SizedBox(height: 8),
        if (isEditing)
          ContentInputField(
            context: context,
            controller: editController!,
            mode: InputMode.edit,
            onSubmit: () {
              if (editController!.text.trim().isNotEmpty) {
                ref.read(forumProvider.notifier).editPost(
                      postId: post.id,
                      content: editController!.text.trim(),
                    );
                ref.read(activeEditProvider.notifier).state = null;
              }
            },
          )
        else
          SelectionArea(
            child: HoverableLinkText(
              text: post.content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.8),
                  ),
            ),
          ),
        const SizedBox(height: 8),
        if (post.location != null) LocationDisplay(location: post.location!),
      ],
    );
  }

  void _navigateToPostPage(BuildContext context, String id) {
    context.goNamed(
      NamedRoute.post.name,
      pathParameters: PostIdParam(PostId(id)).toParams(),
    );
  }
}

/// Displays the post header with author info and tags
class PostHeaderRow extends ConsumerWidget {
  final Post post;
  final double tagAreaPercentage =
      0.3; // Percentage of width allocated for tags
  final double chipSpacing = 8.0;

  const PostHeaderRow({
    super.key,
    required this.post,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate available space for tags
        final double tagAreaWidth = constraints.maxWidth * tagAreaPercentage;

        // Calculate which tags to display
        final tagsInfo =
            _calculateTagsToDisplay(context, tagAreaWidth, post.tags);

        return Row(
          children: [
            // Author info section with adaptive width
            Expanded(
              child: _buildAdaptiveAuthorInfo(context, ref),
            ),

            // Add minimum spacing between author info and tags
            if (tagsInfo.displayedTags.isNotEmpty || tagsInfo.remainingTags > 0)
              const SizedBox(width: 8),

            // Displayed tags with proper spacing
            ...tagsInfo.displayedTags,

            // Show "+n" chip if there are remaining tags
            if (tagsInfo.remainingTags > 0)
              _buildRemainingTagsChip(context, tagsInfo.remainingTags),
          ],
        );
      },
    );
  }

  /// Builds author info with ellipsis handling for narrow screens
  Widget _buildAdaptiveAuthorInfo(BuildContext context, WidgetRef ref) {
    return ContentComponents.buildAuthorInfo(
      context: context,
      ref: ref,
      content: post,
      avatarSize: ThreadLineRenderer.avatarSize,
    );
  }

  /// Calculates which tags can be displayed within the available width
  TagsDisplayInfo _calculateTagsToDisplay(
    BuildContext context,
    double availableWidth,
    List<Tag> tags,
  ) {
    if (tags.isEmpty) {
      return const TagsDisplayInfo(displayedTags: [], remainingTags: 0);
    }

    // Calculate size of the "+n" chip
    final TextPainter plusChipPainter = TextPainter(
      text: TextSpan(
        text: '+${tags.length}',
        style: const TextStyle(fontSize: 10),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();

    final double plusChipWidth = plusChipPainter.width + 16.0;

    // Check if we need to always show the "+n" chip
    bool forceUseRemainingChip = false;

    // Measure the first tag's width to see if it fits
    if (tags.length == 1) {
      final double singleTagWidth = _measureTagWidth(tags.first.tagID);

      // If the single tag is wider than our available space, force using the "+n" chip
      if (singleTagWidth > availableWidth) {
        forceUseRemainingChip = true;
      }
    }

    // If we're forced to use the remaining chip or have multiple tags
    final bool useRemainingChip = tags.length > 1 || forceUseRemainingChip;

    // Calculate available width for tag display
    final double tagDisplayWidth =
        availableWidth - (useRemainingChip ? plusChipWidth : 0);

    List<Widget> displayedTags = [];
    int remainingTags = tags.length;
    double usedWidth = 0.0;

    // If we're not forcing the "+n" chip, try to add tags that fit
    if (!forceUseRemainingChip) {
      // Add tags that fit in the available space
      for (var tag in tags) {
        final double tagWidth = _measureTagWidth(tag.tagID) +
            (displayedTags.isEmpty ? 0 : chipSpacing);

        if (usedWidth + tagWidth > tagDisplayWidth) break;

        displayedTags.add(_buildTagChip(context, tag, chipSpacing));
        usedWidth += tagWidth;
        remainingTags--;
      }
    }

    return TagsDisplayInfo(
      displayedTags: displayedTags,
      remainingTags: remainingTags,
    );
  }

  /// Measures the width a tag would occupy
  double _measureTagWidth(String tagText) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: tagText,
        style: const TextStyle(fontSize: 10),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();

    return textPainter.width + 16.0; // Add padding
  }

  /// Builds a chip widget for a tag
  Widget _buildTagChip(BuildContext context, Tag tag, double rightPadding) {
    final tagChip = Chip(
      label: Text(
        tag.tagID,
        style: const TextStyle(fontSize: 10).copyWith(
          color:
              Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
        ),
      ),
      padding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Padding(
      padding: EdgeInsets.only(right: rightPadding),
      child: post.id == 'onboarding-post'
          ? wrapWithShowcase(
              context: context,
              showcaseKey: postTagKey,
              title: 'Post Tags',
              description: 'Posts can have tags to help categorize them',
              targetShapeBorder: const CircleBorder(),
              child: tagChip,
            )
          : tagChip,
    );
  }

  /// Builds the "+n" chip for remaining tags
  Widget _buildRemainingTagsChip(BuildContext context, int count) {
    return ButtonSemantics(
      label: context.l10n.post_tags_semantics,
      action: context.l10n.post_tags_show_dialog,
      onTap: () => _showAllTags(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: ActionChip(
          onPressed: () => _showAllTags(context),
          materialTapTargetSize: MaterialTapTargetSize.padded,
          label: Text(
            '+$count',
            style: const TextStyle(fontSize: 10).copyWith(
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.8),
            ),
          ),
          padding: EdgeInsets.zero,
          backgroundColor:
              Theme.of(context).colorScheme.secondary.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  void _showAllTags(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ShowPostTagsDialog(tags: post.tags),
    );
  }
}

/// Helper class to store tag display calculation results
class TagsDisplayInfo {
  final List<Widget> displayedTags;
  final int remainingTags;

  const TagsDisplayInfo({
    required this.displayedTags,
    required this.remainingTags,
  });
}

/// Displays location information
class LocationDisplay extends StatelessWidget {
  final Location location;

  const LocationDisplay({
    super.key,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).textTheme.bodyMedium?.color;
    return Row(
      spacing: 2.0,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.location_on,
          size: 16,
          color: color?.withValues(alpha: 0.6),
        ),
        Text(
          _getLocationString(location, context),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color?.withValues(alpha: 0.8),
              ),
        ),
      ],
    );
  }

  String _getLocationString(Location location, BuildContext context) {
    if (location is City) {
      return '${location.getLabel(context.l10n)}, ${location.region.getLabel(context.l10n)}';
    } else if (location is Region) {
      return location.getLabel(context.l10n);
    }
    return '';
  }
}

/// Reply field for creating new responses
/// Comments section with expansion logic
/// Comments section with expansion logic
class CommentsSection extends HookConsumerWidget {
  final Post post;
  final String postId;
  final bool isFullPage;
  final String? focusedResponseId;

  const CommentsSection({
    super.key,
    required this.post,
    required this.postId,
    required this.isFullPage,
    this.focusedResponseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the expansion state for this specific post
    final isExpanded = ref.watch(
      postExpansionProvider.select((state) => state.isPostExpanded(postId)),
    );

    final collapseAllTrigger = ref.watch(collapseAllPostsProvider);

    final animationController = useAnimationController(
      duration: kAnimationDuration,
      initialValue: isExpanded ? 1.0 : 0.0,
    );

    // Update animation when expansion state changes
    useEffect(
      () {
        if (isExpanded) {
          animationController.forward();
        } else {
          animationController.reverse();
        }
        return null;
      },
      [isExpanded],
    );

    // Handle collapse all trigger
    useEffect(
      () {
        Future(() {
          if (isExpanded) {
            // Use the provider to update state
            ref
                .read(postExpansionProvider.notifier)
                .setExpansion(postId, false);
          }
        });
        return null;
      },
      [collapseAllTrigger],
    );

    void toggleExpansion() {
      // Use the provider to toggle expansion state
      ref.read(postExpansionProvider.notifier).toggleExpansion(postId);
    }

    if (post.comments.isEmpty) {
      return const SizedBox(
        height: 8,
      );
    }

    final expansionTile = AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        // Animate border radius from 12 to 0 as expansion progresses
        double radiusProgress;
        if (animationController.value <= 0.1) {
          // Expanding: animate border radius from 12 to 0 in first 10%
          radiusProgress = 1 - (animationController.value / 0.1);
        } else {
          // Fully expanded: keep at 0
          radiusProgress = 0;
        }

        final radiusValue = 12 * radiusProgress;

        final tapHint = isExpanded ? 'Hide responses' : 'Show responses';

        return Semantics(
          onTapHint: isFullPage ? null : tapHint,
          button: !isFullPage,
          child: ListTile(
            // internalAddSemanticForOnTap: false,
            shape: radiusValue > 0
                ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(radiusValue),
                      bottomRight: Radius.circular(radiusValue),
                    ),
                  )
                : null,
            title: Text(
              '${post.responseCount} ${context.l10n.responses}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            trailing: isFullPage
                ? null
                : RotationTransition(
                    turns: Tween(begin: 0.0, end: 0.5).animate(
                      CurvedAnimation(
                        parent: animationController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: const Icon(Icons.expand_more),
                  ),
            onTap: isFullPage ? null : toggleExpansion,
          ),
        );
      },
    );

    return Column(
      children: [
        postId == 'onboarding-post'
            ? wrapWithShowcase(
                context: context,
                ref: ref,
                showcaseKey: postExpansionKey,
                title: 'View Responses',
                description: 'Click here to view any responses to the post',
                targetBorderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                child: expansionTile,
              )
            : expansionTile,

        // Create the comments list widget once
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
          ),
          child: isFullPage
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: CommentsList(
                    comments: post.comments,
                    postId: postId,
                    focusedResponseId: focusedResponseId,
                  ),
                )
              : ClipRect(
                  child: SizeTransition(
                    sizeFactor: CurvedAnimation(
                      parent: animationController,
                      curve: const Interval(0.1, 1.0, curve: Curves.easeInOut),
                    ),
                    axisAlignment: -1,
                    child: ExcludeFocus(
                      excluding: !isExpanded,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: CommentsList(
                          comments: post.comments,
                          postId: postId,
                          focusedResponseId: focusedResponseId,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Displays a list of comments/responses with proper filtering for focused responses
class CommentsList extends ConsumerWidget {
  final List<Response> comments;
  final String postId;
  final String? focusedResponseId;
  final int depth;
  final List<bool> ancestorIsLastResponse;

  const CommentsList({
    super.key,
    required this.comments,
    required this.postId,
    this.focusedResponseId,
    this.depth = 0,
    this.ancestorIsLastResponse = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Filter comments if focused response is provided
    final List<Response> displayResponses =
        depth == 0 && focusedResponseId != null
            ? comments
                .where((response) => response.id == focusedResponseId)
                .toList()
            : comments;

    // Handle case where focused response isn't in top level
    if (displayResponses.isEmpty && depth == 0 && focusedResponseId != null) {
      return FocusedResponseFinder(
        comments: comments,
        focusedResponseId: focusedResponseId!,
        postId: postId,
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayResponses.length,
      itemBuilder: (context, index) {
        final response = displayResponses[index];
        final isFirstResponse = index == 0;
        final isLastResponse = index == displayResponses.length - 1;
        final nextAncestorIsLastResponse =
            List<bool>.from(ancestorIsLastResponse)..add(isLastResponse);

        // Adjust display depth for focused responses
        final displayDepth =
            (focusedResponseId != null && response.id == focusedResponseId)
                ? 0
                : depth;

        return CommentListItem(
          response: response,
          depth: displayDepth,
          isFirstResponse: isFirstResponse,
          isLastResponse: isLastResponse,
          ancestorIsLastResponse: ancestorIsLastResponse,
          postId: postId,
          nextAncestorIsLastResponse: nextAncestorIsLastResponse,
        );
      },
    );
  }
}

/// Individual comment list item with child responses
class CommentListItem extends ConsumerWidget {
  final Response response;
  final int depth;
  final bool isFirstResponse;
  final bool isLastResponse;
  final List<bool> ancestorIsLastResponse;
  final List<bool> nextAncestorIsLastResponse;
  final String postId;

  const CommentListItem({
    super.key,
    required this.response,
    required this.depth,
    required this.isFirstResponse,
    required this.isLastResponse,
    required this.ancestorIsLastResponse,
    required this.nextAncestorIsLastResponse,
    required this.postId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Create input for the effectiveExpansionProvider
    final responseInput = ResponseDisplayInput(
      responseId: response.id,
      childrenDepth: depth + 1,
      availableWidth: MediaQuery.of(context).size.width,
    );

    // Check if this response's children should be shown
    final shouldShowChildren =
        ref.watch(effectiveExpansionProvider(responseInput)) &&
            response.hasChildren &&
            response.replies.isNotEmpty;

    final responseWidget = ResponseWidget(
      response: response,
      depth: depth,
      isLastResponse: isLastResponse,
      ancestorIsLastResponse: ancestorIsLastResponse,
      postId: postId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (depth == 0)
          SizedBox(
            height: isFirstResponse ? 16 : 16,
          ), // Incase of future adjustments
        if (response.id == 'onboarding-response')
          wrapWithShowcase(
            context: context,
            showcaseKey: commentKey,
            title: 'Post Comments',
            description: 'This is how comments on posts appear in the forum',
            targetBorderRadius: BorderRadius.circular(12),
            targetPadding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 0.0),
            child: responseWidget,
          )
        else if (response.id == 'onboarding-nested-response')
          wrapWithShowcase(
            context: context,
            showcaseKey: replyKey,
            title: 'Comment Replies',
            description: 'This is how replies to comments appear in the forum',
            targetBorderRadius: BorderRadius.circular(12),
            targetPadding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 0.0),
            child: responseWidget,
          )
        else
          responseWidget,
        if (shouldShowChildren)
          CommentsList(
            comments: response.replies,
            postId: postId,
            depth: depth + 1,
            ancestorIsLastResponse: nextAncestorIsLastResponse,
          ),
      ],
    );
  }
}

/// Widget to find and display a focused response that isn't at the top level
class FocusedResponseFinder extends ConsumerWidget {
  final List<Response> comments;
  final String focusedResponseId;
  final String postId;

  const FocusedResponseFinder({
    super.key,
    required this.comments,
    required this.focusedResponseId,
    required this.postId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Try to find the response in the current comments
    for (final response in comments) {
      if (response.id == focusedResponseId) {
        return _buildFocusedResponse(context, ref, response);
      }

      // Check in nested responses if available
      if (response.replies.isNotEmpty) {
        final nestedResult =
            _findInNestedResponses(context, ref, response.replies);
        if (nestedResult != null) {
          return nestedResult;
        }
      }
    }

    // Not found
    return const SizedBox.shrink();
  }

  Widget? _findInNestedResponses(
    BuildContext context,
    WidgetRef ref,
    List<Response> responses,
  ) {
    for (final response in responses) {
      if (response.id == focusedResponseId) {
        return _buildFocusedResponse(context, ref, response);
      }

      if (response.replies.isNotEmpty) {
        final nestedResult =
            _findInNestedResponses(context, ref, response.replies);
        if (nestedResult != null) {
          return nestedResult;
        }
      }
    }
    return null;
  }

  Widget _buildFocusedResponse(
    BuildContext context,
    WidgetRef ref,
    Response response,
  ) {
    // Create input for the effectiveExpansionProvider
    final responseInput = ResponseDisplayInput(
      responseId: response.id,
      childrenDepth: 1,
      availableWidth: MediaQuery.of(context).size.width,
    );

    // Check if this response's children should be shown
    final shouldShowChildren =
        ref.watch(effectiveExpansionProvider(responseInput)) &&
            response.hasChildren &&
            response.replies.isNotEmpty;

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        ResponseWidget(
          response: response,
          depth: 0, // Display at depth 0
          isLastResponse: true,
          ancestorIsLastResponse: const [],
          postId: postId,
        ),
        if (shouldShowChildren)
          CommentsList(
            comments: response.replies,
            postId: postId,
            depth: 1, // Children start at depth 1
            ancestorIsLastResponse: const [true],
          ),
      ],
    );
  }
}

/// Controller for managing response focus and loading
class ResponseFocusController extends StateNotifier<void> {
  final Ref ref;

  ResponseFocusController(this.ref) : super(null);

  Future<void> ensureFocusedResponseLoaded(
    List<Response> responses,
    String focusedId,
  ) async {
    // Check if the response is at this level
    final responseAtThisLevel =
        responses.where((r) => r.id == focusedId).isNotEmpty;
    if (responseAtThisLevel) {
      // Make sure its replies are loaded if it has any
      final response = responses.firstWhere((r) => r.id == focusedId);
      if (response.hasChildren && response.replies.isEmpty) {
        final nestedResponsesAsync =
            ref.read(nestedResponseProvider(response.id).future);
        final nestedResponses = await nestedResponsesAsync;

        // Add replies to the response
        final updatedResponse = response.copyWith(
          replies: nestedResponses,
        );

        // Set expansion state in the provider
        ref
            .read(desiredResponseExpansionProvider.notifier)
            .setExpansion(response.id, true);

        // Update the response in the forum state
        ref.read(forumProvider.notifier).updateResponse(updatedResponse);
      }
      return;
    }

    // Otherwise, recursively check nested responses
    for (final response in responses) {
      if (response.hasChildren) {
        // If the replies haven't been loaded yet, load them
        if (response.replies.isEmpty) {
          final nestedResponsesAsync =
              ref.read(nestedResponseProvider(response.id).future);
          final nestedResponses = await nestedResponsesAsync;

          // Create updated response with loaded replies
          final updatedResponse = response.copyWith(
            replies: nestedResponses,
          );

          // Now check the loaded replies
          if (await _checkNestedResponsesForFocused(
            nestedResponses,
            focusedId,
          )) {
            // Set expansion state in the provider since we found the focused response
            ref
                .read(desiredResponseExpansionProvider.notifier)
                .setExpansion(response.id, true);

            // Update the response in the forum state
            ref.read(forumProvider.notifier).updateResponse(updatedResponse);
            return; // Found it
          } else {
            // Still update the response with loaded replies, but don't expand
            ref.read(forumProvider.notifier).updateResponse(updatedResponse);
          }
        } else {
          // Replies are already loaded, check them
          if (await _checkNestedResponsesForFocused(
            response.replies,
            focusedId,
          )) {
            // Set expansion state in the provider
            ref
                .read(desiredResponseExpansionProvider.notifier)
                .setExpansion(response.id, true);

            ref.read(forumProvider.notifier).updateResponse(response);
            return; // Found it
          }
        }
      }
    }
  }

  Future<bool> _checkNestedResponsesForFocused(
    List<Response> responses,
    String focusedId,
  ) async {
    // Direct match at this level
    if (responses.any((r) => r.id == focusedId)) {
      return true;
    }

    // Check nested responses
    for (final response in responses) {
      if (response.hasChildren) {
        if (response.replies.isEmpty) {
          // Load nested responses if not already loaded
          final nestedResponsesAsync =
              ref.read(nestedResponseProvider(response.id).future);
          final nestedResponses = await nestedResponsesAsync;

          // Create updated response with loaded replies
          final updatedResponse = response.copyWith(
            replies: nestedResponses,
          );

          // Check if focused response is in these nested responses
          if (await _checkNestedResponsesForFocused(
            nestedResponses,
            focusedId,
          )) {
            // Set expansion state in the provider
            ref
                .read(desiredResponseExpansionProvider.notifier)
                .setExpansion(response.id, true);

            // Update the response in the forum state
            ref.read(forumProvider.notifier).updateResponse(updatedResponse);
            return true;
          } else {
            // Still update the response with loaded replies, but don't expand
            ref.read(forumProvider.notifier).updateResponse(updatedResponse);
          }
        } else if (await _checkNestedResponsesForFocused(
          response.replies,
          focusedId,
        )) {
          // Set expansion state in the provider
          ref
              .read(desiredResponseExpansionProvider.notifier)
              .setExpansion(response.id, true);

          ref.read(forumProvider.notifier).updateResponse(response);
          return true;
        }
      }
    }

    return false;
  }
}

/// Provider for managing response focus
final responseFocusControllerProvider =
    StateNotifierProvider<ResponseFocusController, void>((ref) {
  return ResponseFocusController(ref);
});
