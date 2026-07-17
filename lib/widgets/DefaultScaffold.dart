import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/new_post_button.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/refresh_button.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_dashboard_provider.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/supportWidget.dart';

final fabOpacityProvider = Provider.autoDispose<double>((ref) {
  final isTourActive = ref.watch(showcaseInProgressProvider);

  if (isTourActive) {
    return 0.0;
  }

  final scrollOffset = ref.watch(forumScrollOffsetProvider);

  return ((scrollOffset - 300) / 100).clamp(0.0, 1.0);
});

enum NavigationItem {
  Supporters(
    Icons.people,
    Icons.people_outline,
    NamedRoute.home,
  ),
  Forum(
    Icons.forum,
    Icons.forum_outlined,
    NamedRoute.forum,
  ),
  MyChats(
    Icons.chat_bubble,
    Icons.chat_bubble_outline,
    NamedRoute.chats,
  ),
  Emergency(
    Icons.emergency,
    Icons.emergency_outlined,
    NamedRoute.emergency,
  ),
  MyProfile(
    Icons.account_circle,
    Icons.account_circle_outlined,
    NamedRoute.edit_profile,
  );

  const NavigationItem(
    this.activeIcon,
    this.inactiveIcon,
    this.route,
  );

  final IconData activeIcon;
  final IconData inactiveIcon;
  final NamedRoute route;

  String getLabel(AppLocalizations l10n) => switch (this) {
        Supporters => l10n.supporters,
        Forum => l10n.forum,
    Emergency => l10n.support_emergency,
        MyChats => l10n.my_chats,
        MyProfile => l10n.my_profile,
      };
}

class DefaultScaffold extends HookConsumerWidget {
  const DefaultScaffold(
    this.bodyWidget, {
    super.key,
    this.showNavigation = true,
    this.appBar,
  });

  final Widget bodyWidget;
  final bool showNavigation;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cfg = router.configuration;
    final del = router.routerDelegate;

    // LEGACY (login invite flow): restricted nav for emergency_contact_only users.
    // final isEmergencyContactOnly =
    //     ref.watch(hasEmergencyContactOnlyAccessProvider).valueOrNull ?? false;
    // final visibleNavigation = isEmergencyContactOnly
    //     ? [NavigationItem.Emergency, NavigationItem.MyProfile]
    //     : NavigationItem.values;
    // if (isEmergencyContactOnly &&
    //     !isAllowedRouteForEmergencyInviteContact(location)) { ... }

    const visibleNavigation = NavigationItem.values;

    final location = del.currentConfiguration.fullPath;

    debugPrint("LOCATION: $location");

    final selectedNavigation = visibleNavigation
        .sortBy(
          Order.by(
            (e) =>
                cfg.namedLocation(e.route.name).matchAsPrefix(location)?.end ??
                0,
            Order.orderInt,
          ),
        )
        .lastOrNull;

    final selectedNavigationIndex =
        selectedNavigation?.call(visibleNavigation.indexOf);

    // Only show fab on top-level routes; hide on declare emergency where it overlaps controls.
    final showFab = visibleNavigation.any(
          (item) => router.namedLocation(item.route.name) == location,
        ) &&
        !location.contains('/declare');

    double railWidth = 96;

    final showRail = showNavigation &&
        MediaQuery.sizeOf(context).width > AppTheme.maxContentWidth + railWidth;

    onNavIndexSelected(int value) {
      final item = visibleNavigation[value];
      if (item == NavigationItem.Emergency) {
        ref.read(emergencyTabIndexProvider.notifier).state = 0;
      }
      router.goTyped(item.route);
    }

    final navigationRail = Container(
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: theme.colorScheme.scrim,
            width: 0.8,
          ),
        ),
      ),
      child: SizedBox(
        width: railWidth,
        child: NavigationRail(
          groupAlignment: -0.9,
          minWidth: railWidth,
          labelType: NavigationRailLabelType.all,
          destinations: visibleNavigation
              .map(
                (e) => NavigationRailDestination(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  icon: Icon(e.inactiveIcon),
                  selectedIcon: Icon(e.activeIcon),
                  label: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.0,
                    child: Text(
                      e.getLabel(context.l10n),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
              .toList(),
          selectedIndex: selectedNavigationIndex,
          onDestinationSelected: onNavIndexSelected,
        ),
      ),
    );

    const contentFocusOrder = NumericFocusOrder(0.0);
    const navFocusOrder = NumericFocusOrder(-1.0);

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Scaffold(
        appBar: appBar,
        body: Stack(
          children: [
            Row(
              children: [
                if (showRail) SizedBox(width: railWidth),
                FocusTraversalOrder(
                  order: contentFocusOrder,
                  child: Expanded(
                    child: Stack(
                      children: [SafeArea(child: bodyWidget)],
                    ),
                  ),
                ),
              ],
            ),
            if (showRail)
              FocusTraversalOrder(
                order: navFocusOrder,
                child: navigationRail,
              ),
          ],
        ),
        floatingActionButton: showNavigation && showFab
            ? MainPageScaffoldFab(
                selectedNavigation: selectedNavigation,
              )
            : null,
        // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: !showNavigation || showRail
            ? null
            : FocusTraversalOrder(
                order: navFocusOrder,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.scrim,
                      ),
                    ),
                  ),
                  child: NavigationBar(
                    onDestinationSelected: onNavIndexSelected,
                    selectedIndex: selectedNavigationIndex ?? -1,
                    destinations: visibleNavigation
                        .map(
                          (e) => NavigationDestination(
                            icon: Icon(e.inactiveIcon),
                            selectedIcon: Icon(e.activeIcon),
                            label: e.getLabel(context.l10n),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
      ),
    );
  }
}

class SlideUpFabAnimator extends FloatingActionButtonAnimator {
  const SlideUpFabAnimator();

  @override
  Offset getOffset({
    required Offset begin,
    required end,
    required double progress,
  }) {
    return Offset.lerp(begin, end, progress)!;
  }

  @override
  Animation<double> getRotationAnimation({required Animation<double> parent}) {
    return parent;
  }

  @override
  Animation<double> getScaleAnimation({required Animation<double> parent}) {
    return Tween<double>(begin: 0, end: 1).animate(parent);
  }
}

class MainPageScaffoldFab extends HookConsumerWidget {
  const MainPageScaffoldFab({super.key, this.selectedNavigation});
  final NavigationItem? selectedNavigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0, right: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (selectedNavigation == NavigationItem.Forum)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: NewPostButton(
                      inScaffold: true,
                    ),
                  ),
                const SupportButton(),
              ],
            ),
          ),
        ),
        if (selectedNavigation == NavigationItem.Forum)
          Positioned(
            bottom: 16.0,
            left: MediaQuery.of(context).size.width > 864 ? 128 : 32,
            right: 0,
            child: Center(
              child: RefreshButton(
                inScaffold: true,
              ),
            ),
          ),
      ],
    );
  }
}

class BgContainer extends StatelessWidget {
  const BgContainer(this.child, {super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: context.theme.scaffoldBackgroundColor),
      child: child,
    );
  }
}
