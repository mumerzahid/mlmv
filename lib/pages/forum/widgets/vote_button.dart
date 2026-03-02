import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/auth/QuickAuthWidget.dart';
import 'package:peer_support_mlmv/pages/forum/model/content.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/showcase_wrapper.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class VoteButton extends ConsumerWidget {
  final Content content;
  final void Function(Vote) onVote;

  const VoteButton({
    super.key,
    required this.content,
    required this.onVote,
  });

  void _handleVoteAction(BuildContext context, WidgetRef ref, Vote vote) {
    showQuickAuthDialogOrElse(
      context,
      ref,
      () {
        onVote(vote);
      },
      action: context.l10n.vote_action,
    );
  }

  Widget _buildVoteButton({
    required BuildContext context,
    required WidgetRef ref,
    required Vote vote,
    required bool isActive,
    required IconData iconData,
    required Color activeColor,
    required String activeLabel,
    required String inactiveLabel,
    required String activeAction,
    required String inactiveAction,
  }) {
    return ButtonSemantics(
      label: isActive ? activeLabel : inactiveLabel,
      action: isActive ? activeAction : inactiveAction,
      onTap: () => _handleVoteAction(context, ref, vote),
      child: SizedBox(
        width: 32,
        height: 32,
        child: IconButton(
          icon: Icon(
            iconData,
            color:
                isActive ? activeColor : context.theme.colorScheme.onTertiary,
          ),
          onPressed: () => _handleVoteAction(context, ref, vote),
          splashRadius: 18,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _wrapWithShowcaseIfOnboarding({
    required BuildContext context,
    required Widget child,
    required GlobalKey showcaseKey,
    required String title,
    required String description,
    ShapeBorder targetShapeBorder = const CircleBorder(),
    EdgeInsets targetPadding = EdgeInsets.zero,
  }) {
    if (content.id == 'onboarding-post') {
      return wrapWithShowcase(
        context: context,
        showcaseKey: showcaseKey,
        title: title,
        description: description,
        targetShapeBorder: targetShapeBorder,
        targetPadding: targetPadding,
        child: child,
      );
    }
    return child;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scoreWidget = Container(
      constraints: const BoxConstraints(minWidth: 16),
      child: Text(
        content.score.toString(),
        style: Theme.of(context).textTheme.bodyMedium,
        textAlign: TextAlign.center,
      ),
    );

    final upvoteWidget = _buildVoteButton(
      context: context,
      ref: ref,
      vote: Vote.Upvote,
      isActive: content.userVote.isUpvote == true,
      iconData: Icons.arrow_upward,
      activeColor: Colors.orange,
      activeLabel: context.l10n.upvote_active_label,
      inactiveLabel: context.l10n.upvote_label,
      activeAction: context.l10n.upvote_remove_action,
      inactiveAction: context.l10n.upvote_action,
    );

    final downvoteWidget = _buildVoteButton(
      context: context,
      ref: ref,
      vote: Vote.Downvote,
      isActive: content.userVote.isDownvote == true,
      iconData: Icons.arrow_downward,
      activeColor: Colors.blue,
      activeLabel: context.l10n.downvote_active_label,
      inactiveLabel: context.l10n.downvote_label,
      activeAction: context.l10n.downvote_remove_action,
      inactiveAction: context.l10n.downvote_action,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _wrapWithShowcaseIfOnboarding(
          context: context,
          child: upvoteWidget,
          showcaseKey: upvoteKey,
          title: 'Upvote',
          description: 'Upvote helpful content',
        ),
        _wrapWithShowcaseIfOnboarding(
          context: context,
          child: scoreWidget,
          showcaseKey: scoreKey,
          title: 'Overall Score',
          description: 'Helpful content will have a positive score',
          targetPadding: const EdgeInsets.symmetric(
            horizontal: 8.0,
            vertical: 6.0,
          ),
        ),
        _wrapWithShowcaseIfOnboarding(
          context: context,
          child: downvoteWidget,
          showcaseKey: downvoteKey,
          title: 'Downvote',
          description: 'Downvote harmful, misleading, or stigmatizing content',
        ),
      ],
    );
  }
}
