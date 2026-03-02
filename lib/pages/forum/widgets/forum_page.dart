import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/pages/forum/state/onboarding_provider.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/new_post_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/post_widget.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/refresh_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/showcase_wrapper.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/tour_button.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/pages/discover/discover_filters.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:peer_support_mlmv/widgets/AccessibilityConfigButton.dart';
import 'package:peer_support_mlmv/widgets/loading_logo.dart';
import 'package:peer_support_mlmv/widgets/max_content_width_container.dart';
import 'package:url_launcher/url_launcher_string.dart';

class ForumPage extends HookConsumerWidget {
  const ForumPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('ForumPage build');

    // NOTE: We no longer permanently "end" the showcase here via useEffect.
    // We strictly handle the visual toggle via MediaQuery checks in the widgets below.
    // This allows the showcase to reappear if the user turns off the screen reader.

    // Use the showcase builder from the extracted file
    return const ForumShowcase(
      child: ForumPageContent(),
    );
  }
}

class ForumPageContent extends HookConsumerWidget {
  const ForumPageContent({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scrollController = ref.watch(forumScrollControllerProvider);

    // Check local accessibility state for immediate UI updates
    final isScreenReader = MediaQuery.of(context).accessibleNavigation;

    // Hide the onboarding "dummy" posts if screen reader is on,
    // even if the provider says the showcase is technically "in progress".
    final showcaseInProgress =
        ref.watch(showcaseInProgressProvider) && !isScreenReader;

    return RefreshIndicator(
      onRefresh: () => ref.read(forumProvider.notifier).refreshPosts(),
      child: CustomScrollView(
        controller: scrollController,
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: AppTheme.pagePaddingScrollable,
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == 0) return const _ForumPageHeader();
                  if (index == 1 && !showcaseInProgress) {
                    return const DiscoverFiltersWidget();
                  }
                  return null;
                },
                childCount: 2,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: SizedBox(
                width: 832,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36.0),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: MediaQuery.of(context).accessibleNavigation
                            ? SizedBox.shrink()
                            : TourButton(),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: wrapWithShowcase(
                          context: context,
                          showcaseKey: newPostButtonKey,
                          title: 'Create Post',
                          description:
                              'Click here to create a new post in the forum',
                          targetBorderRadius: BorderRadius.circular(12),
                          child: const NewPostButton(),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: wrapWithShowcase(
                          context: context,
                          showcaseKey: refreshButtonKey,
                          title: 'Refresh',
                          description:
                              'Click here to refresh the forum and see new posts',
                          targetShapeBorder: const CircleBorder(),
                          child: const RefreshButton(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: AppTheme.pagePaddingScrollable,
            sliver:
                showcaseInProgress ? const OnboardingPost() : const PostsList(),
          ),
          if (!showcaseInProgress)
            const SliverPadding(
              padding: AppTheme.pagePaddingScrollable,
              sliver: SliverToBoxAdapter(
                child: LoadingLogo(),
              ),
            ),
        ],
      ),
    );
  }
}

class _ForumPageHeader extends StatelessWidget {
  const _ForumPageHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final logo = Tooltip(
      message: 'Forum',
      child: TextButton(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('My Life My Voice', style: theme.textTheme.labelLarge),
            const SizedBox(width: 8),
            SvgPicture.asset(
              theme.svgLogoAsset,
              width: 32,
            ),
          ],
        ),
        onPressed: () {
          launchUrlString("https://www.mylifemyvoice.org.nz");
        },
      ),
    );

    return Stack(
      children: [
        Align(
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              top: 64,
              bottom: 32 + 16,
            ),
            child: Text(
              'Forum',
              style: context.titleStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const Align(
          alignment: Alignment.topLeft,
          child: AccessibilityConfigButton(),
        ),
        Align(
          alignment: Alignment.topRight,
          child: ExcludeSemantics(child: logo),
        ),
      ],
    );
  }
}

class OnboardingPost extends ConsumerWidget {
  const OnboardingPost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('OnboardingPost build');
    final onboardingPost = ref.watch(onboardingPostProvider);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 6,
        ),
        child: MaxWidthContent(
          wrapWithShowcase(
            context: context,
            showcaseKey: postKey,
            title: 'Forum Posts',
            description: 'This is how posts appear in the forum',
            targetBorderRadius: BorderRadius.circular(12),
            child: PostWidget(
              // key: ValueKey(onboardingPost.id),
              postId: onboardingPost.id,
              // isFullPage: false,
              isOnboarding: true,
            ),
          ),
        ),
      ),
    );
  }
}

class PostsList extends ConsumerWidget {
  const PostsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('PostsList build');
    final filteredPosts = ref.watch(filteredStalePostsProvider);

    if (filteredPosts.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverList.builder(
      itemCount: filteredPosts.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: MaxWidthContent(
            PostWidget(
              key: ValueKey(filteredPosts[index].id),
              postId: filteredPosts[index].id,
            ),
          ),
        );
      },
    );
  }
}
