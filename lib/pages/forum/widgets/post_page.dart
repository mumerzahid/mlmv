import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/post_widget.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/response_widget.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart'; // Add this import

class PostPage extends ConsumerWidget {
  final PostId postId;
  final ResponseId? focusedResponseId;

  const PostPage({
    super.key,
    required this.postId,
    this.focusedResponseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(forumProvider.notifier).refreshSinglePost(postId.id),
        child: SingleChildScrollView(
          child: Padding(
            padding: AppTheme.pagePaddingScrollable,
            child: MaxWidthContent(
              PostWidget(
                postId: postId.id,
                isFullPage: true,
                focusedResponseId: focusedResponseId?.id,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
