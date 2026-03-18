import 'package:extended_wrap/extended_wrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';

import 'package:peer_support_mlmv/model/User.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/pages/profile/user_avatar.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/util/compare_bool.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/ExpandableButton.dart';
import 'package:peer_support_mlmv/widgets/Tag.dart';

// Constants for padding and margins to maintain consistency
const double verticalPadding = 4.0;
const double horizontalPadding = 0;

class SupporterItem extends HookConsumerWidget {
  const SupporterItem({
    super.key,
    required this.user,
  });

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpanded = useState(false);
    final expandable = user.tags.length > _ChipTagsWidget.MINIMISED_TAG_COUNT ||
        user.bio.isNotEmpty;
    final animationController =
        useAnimationController(duration: AppTheme.defaultAnimationDuration);

    useEffect(
      () {
        isExpanded.value
            ? animationController.forward()
            : animationController.reverse();
        return null;
      },
      [isExpanded.value],
    );

    final expandAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: ReverseAnimation(animationController),
        curve: Curves.easeInOut,
      ),
    );

    return Material(
      shape: Border.fromBorderSide(Divider.createBorderSide(context)),
      child: Stack(
        children: [
          ExcludeSemantics(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SizeTransition(
                  axisAlignment: 1.0,
                  sizeFactor: expandAnimation,
                  child: _UserDetailIconsWidget(user: user),
                ),
              ),
            ),
          ),
          ExpandableButton(
            expandedChild: expandable
                ? ExpandedChildWidget(
                    user: user,
                    isExpanded: isExpanded,
                    animationController: animationController,
                  )
                : null,
            onButtonTap: () {
              context.goTyped(
                NamedRoute.profile,
                params: [UserIdParam(user.uuid)],
              );
            },
            semanticLabel: context.l10n.profile_chip_semantic,
            onExpansionChanged: (expanded) {
              isExpanded.value = expanded;
            },
            child: SupporterItemChild(
              user: user,
              isExpanded: isExpanded,
              animationController: expandAnimation,
            ),
          ),
        ],
      ),
    );
  }
}

class SupporterItemChild extends StatelessWidget {
  const SupporterItemChild({
    super.key,
    required this.user,
    required this.isExpanded,
    required this.animationController,
  });

  final User user;
  final ValueNotifier<bool> isExpanded;
  final Animation<double> animationController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Semantics(
        label: [
          user.name,
          if (user.location != null)
            context.l10n.tts_user_details_location(
              user.location!.getLabel(context.l10n),
            ),
          if (user.is_verified) context.l10n.tts_user_details_is_verified,
          if (user.tags.isNotEmpty)
            "tagged with ${user.tags.map((e) => e.getLabel(context.l10n)).join(', ')}.",
        ].join(', '),
        excludeSemantics: true,
        onTapHint: context.l10n.profile_chip_hint,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: UserAvatar(
                size: 64 * 1.5,
                userId: user.uuid,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  //spacing for the details at the top right
                  SizeTransition(
                    axisAlignment: -1.0,
                    sizeFactor: animationController,
                    child: const Text(' '),
                  ),
                  Text(
                    user.name,
                    style: context.headlineStyle,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  if (user.tags.isNotEmpty)
                    SizeTransition(
                      axisAlignment: -1.0,
                      sizeFactor: animationController,
                      child: _ChipTagsWidget(
                        user: user,
                        expanded: false,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExpandedChildWidget extends StatelessWidget {
  const ExpandedChildWidget({
    super.key,
    required this.user,
    required this.isExpanded,
    required this.animationController,
  });

  final User user;
  final ValueNotifier<bool> isExpanded;
  final AnimationController animationController;

  @override
  Widget build(BuildContext context) {
    final fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 1,
      ), // Prevent low opacity border overlap
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              style: BorderStyle.solid,
              color: AppTheme.outlineGrey.withOpacity(0.3),
            ),
          ),
        ),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FadeTransition(
              opacity: fadeAnimation,
              child: Column(
                children: [
                  _UserDetailIconsWidget(user: user),
                  const SizedBox(height: 16),
                  _ChipTagsWidget(user: user, expanded: true),
                  if (user.bio.isNotEmpty)
                    Semantics(
                      container: true,
                      label: context.l10n.profile_chip_bio,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(user.bio),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserDetailIconsWidget extends StatelessWidget {
  const _UserDetailIconsWidget({
    required this.user,
  });

  final User user;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (user.location != null)
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Semantics(
                    label: context.l10n.profile_location,
                    child: Text(
                      user.location!.getLabel(context.l10n),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                Icon(
                  AppTheme.location_icon,
                  color: context.theme.colorScheme.secondaryContainer,
                ),
              ],
            ),
          ),
        if (user.is_verified)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.verified),
              const Icon(AppTheme.qualification_icon),
            ],
          ),
      ],
    );
  }
}

class _ChipTagsWidget extends ConsumerWidget {
  const _ChipTagsWidget({
    required this.user,
    required this.expanded,
  });

  final User user;
  final bool expanded;

  static const MINIMISED_TAG_COUNT = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(discoverFilterProvider);

    List<Tag> sortedTags = user.tags.toList()
      ..sort((a, b) => -filters.matchTag(a).compareTo(filters.matchTag(b)));

    final List<Widget> tagWidgets = sortedTags
        .map(
          (tag) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: CompactTagWidget(
              label: tag.getLabel(context.l10n),
              highlighted: filters.matchTag(tag),
            ),
          ),
        )
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Semantics(
        label: context.l10n.profile_tags,
        container: true,
        child: ExtendedWrap(
          overflowWidget: tagWidgets.isNotEmpty && !expanded
              ? const CompactTagWidget(label: '...')
              : null,
          maxLines: expanded ? 10 : 1,
          direction: Axis.horizontal,
          runSpacing: 8,
          children: tagWidgets,
        ),
      ),
    );
  }
}
