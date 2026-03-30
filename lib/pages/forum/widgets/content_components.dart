// content_components.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/time_utils.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';

class ContentComponents {
  static Widget buildAuthorInfo({
    required BuildContext context,
    required WidgetRef ref,
    required Content content,
    required double avatarSize,
  }) {
    final userAsyncValue = ref.watch(publicUserProvider(content.authorId));
    final user = userAsyncValue.valueOrNull;
    final userName = userAsyncValue.when(
      data: (user) => user.name,
      loading: () => '',
      error: (error, stack) => 'Anonymous',
    );

    void navigateToProfile() {
      if (user != null) {
        context.goNamed(
          NamedRoute.profile.name,
          pathParameters: UserIdParam(content.authorId).toParams(),
        );
      }
    }

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          if (user != null)
            ExcludeSemantics(
              child: GestureDetector(
                onTap: navigateToProfile,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: UserAvatar(size: avatarSize, userId: content.authorId),
                ),
              ),
            )
          else
            ExcludeSemantics(
              child: UserAvatar(size: avatarSize, userId: content.authorId),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  // 1. Wrap Username in Semantics with SortKey 0
                  child: Semantics(
                    sortKey: const OrdinalSortKey(0),
                    container: true,
                    child: user != null
                        ? HoverableUsername(
                            username: userName,
                            onTap: navigateToProfile,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                          )
                        : SelectionArea(
                            child: Text(
                              userName,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                  ),
                ),
                if (user?.is_verified == true)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Tooltip(
                      message: context.l10n.verified_badge_tooltip,
                      // 2. Add SortKey 1 to Verified Badge
                      child: Semantics(
                        sortKey: const OrdinalSortKey(1),
                        label: context.l10n.verified_badge_label,
                        child: Icon(
                          Icons.star_border,
                          size: avatarSize * 0.6,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                // 3. Wrap Timestamp in Semantics with SortKey 2
                Semantics(
                  sortKey: const OrdinalSortKey(2),
                  child: SelectionArea(
                    child: Text(
                      ' • ${timeAgo(content.createdAt, contentType: content.type)}${ContentComponents._buildEditedIndicator(content, user, ref)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withValues(alpha: 0.5),
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Future<bool?> showDeleteDialog({
    required BuildContext context,
    required Content content,
  }) {
    // Use content.type.name or a getter that returns a friendly string
    final contentTypeName = _getContentTypeName(content.type);
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Delete $contentTypeName'),
        content: Text(
          'Are you sure you want to delete this ${contentTypeName.toLowerCase()}? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Semantics(
              onTapHint: 'cancel deleting content',
              child: const Text('Cancel'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Semantics(
              onTapHint: 'delete content',
              child: const Text('Delete'),
            ),
          ),
        ],
      ),
    );
  }

  static void showDeleteResultSnackbar({
    required BuildContext context,
    required Content content,
    bool success = true,
    String? errorMessage,
  }) {
    final contentTypeName = _getContentTypeName(content.type);
    final message = success
        ? '$contentTypeName deleted successfully'
        : 'Failed to delete ${contentTypeName.toLowerCase()}: $errorMessage';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  static String _getContentTypeName(ContentType type) {
    switch (type) {
      case ContentType.post:
        return 'Post';
      case ContentType.response:
        return 'Response';
    }
  }

  static String _buildEditedIndicator(
    Content content,
    dynamic user,
    WidgetRef ref,
  ) {
    if (!content.showEditedIndicator || content.editedAt == null) return '';

    final editedTimeAgo = timeAgo(content.editedAt!, contentType: content.type);

    debugPrint(
        'Edit indicator check - editedByUserId: ${content.editedByUserId?.value}, authorId: ${content.authorId.value}',);

    // If no editor user ID, or if author edited their own content
    if (content.editedByUserId == null ||
        content.editedByUserId?.value == content.authorId.value) {
      return ' • edited $editedTimeAgo';
    }

    // Content was edited by someone other than the author
    // Fetch the editor's user data to check their role
    final editorUserAsync =
        ref.watch(publicUserProvider(content.editedByUserId!));

    debugPrint(
      'Edit indicator - editorUser: ${editorUserAsync.valueOrNull?.name}, is_admin: ${editorUserAsync.valueOrNull?.is_admin}, is_mod: ${editorUserAsync.valueOrNull?.is_mod}, hasValue: ${editorUserAsync.hasValue}',
    );

    // Check if we have data
    return editorUserAsync.when(
      data: (editorUser) {
        // Check the editor's role
        if (editorUser.is_admin == true) {
          return ' • edited $editedTimeAgo';
        } else if (editorUser.is_mod == true) {
          return ' • edited $editedTimeAgo';
        }
        // Fallback (shouldn't normally happen - non-admin/non-mod editing)
        return ' • edited $editedTimeAgo';
      },
      loading: () {
        // Still loading - show generic edited message
        return ' • edited $editedTimeAgo';
      },
      error: (error, stack) {
        // Error loading user data (likely due to permissions - anon users can't see non-supporters)
        // Show generic edited message to avoid misleading users
        debugPrint('Error loading editor user data: $error');
        return ' • edited $editedTimeAgo';
      },
    );
  }
}

class HoverableUsername extends StatefulWidget {
  final String username;
  final VoidCallback onTap;
  final TextStyle? style;

  const HoverableUsername({
    super.key,
    required this.username,
    required this.onTap,
    this.style,
  });

  @override
  State<HoverableUsername> createState() => _HoverableUsernameState();
}

class _HoverableUsernameState extends State<HoverableUsername> {
  bool _hovered = false;

  late final TapGestureRecognizer _tapRecognizer;

  @override
  void initState() {
    super.initState();
    _tapRecognizer = TapGestureRecognizer()..onTap = widget.onTap;
  }

  @override
  void dispose() {
    _tapRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = widget.style ??
        Theme.of(context).textTheme.bodyMedium ??
        const TextStyle();

    return SelectionArea(
      child: Semantics(
        onTapHint: 'view user profile',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Text.rich(
            TextSpan(
              text: widget.username,
              style: baseStyle.copyWith(
                decoration: _hovered ? TextDecoration.underline : null,
                decorationThickness: 2,
              ),
              recognizer: _tapRecognizer, // ← clickable
              mouseCursor: SystemMouseCursors.click, // ← cursor
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
            ),
          ),
        ),
      ),
    );
  }
}
