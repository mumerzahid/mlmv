import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/responsive_thread_extension.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:peer_support_mlmv/util/theme.dart';

/// Providers and utilities for the forum showcase feature.
/// This file contains all showcase-related logic to keep the main forum page code clean.
///
class ForumShowcaseControlWidget extends HookConsumerWidget {
  const ForumShowcaseControlWidget({super.key, required this.child});
  final Widget child;

  /// A class that provides showcase-related utilities
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Safety check: if accessibility is on, we shouldn't be here (parent handles it),
    // but return child just in case.
    if (MediaQuery.of(context).accessibleNavigation) {
      return child;
    }

    final showcaseWidgetState = ShowCaseWidget.of(context);

    ref.listen(showcaseStateProvider, (prev, nextState) {
      // We must explicitly start the showcase visual overlay if:
      // 1. It wasn't running before (prev is NoShowcase)
      // 2. It is running now (nextState is ShowcaseInProgress)
      // This handles the "Tour Button" press.
      final shouldStart = prev is NoShowcase && nextState is ShowcaseInProgress;

      applyShowcaseState(
        nextState,
        showcaseWidgetState,
        startShowcase: shouldStart,
      );
    });

    useEffect(
      () {
        // On mount (or when screen reader is turned off), if the state is InProgress,
        // we must start the visual overlay to restore the tutorial.
        final shouldStart =
            ref.read(showcaseStateProvider) is ShowcaseInProgress;

        applyShowcaseState(
          ref.read(showcaseStateProvider),
          showcaseWidgetState,
          startShowcase: shouldStart,
        );
        return null;
      },
      // Only run on mount
      const [],
    );

    return child;
  }

  void applyShowcaseState(
    ShowcaseState showcaseState,
    ShowCaseWidgetState showcaseWidgetState, {
    required bool startShowcase,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!showcaseWidgetState.mounted) return;

      switch (showcaseState) {
        case NoShowcase():
          showcaseWidgetState.dismiss();
          break;
        case ShowcaseInProgress(currentStep: final currentStep):
          showcaseWidgetState.ids = ShowcaseStep.allShowcaseKeys;
          showcaseWidgetState.activeWidgetId = currentStep;

          // If we are starting fresh (Button Press) or restoring (Mount),
          // we must call startShowCase to inject the overlay.
          if (startShowcase) {
            showcaseWidgetState.startShowCase(ShowcaseStep.allShowcaseKeys);
          }
          break;
      }
      // Force UI update
      // ignore: invalid_use_of_protected_member
      showcaseWidgetState.setState(() {});
    });
  }
}

class ForumShowcase extends ConsumerWidget {
  const ForumShowcase({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // HARD DISABLE: If screen reader is detected, return child immediately.
    // This prevents the ShowCaseWidget overlay from being inserted into the tree.
    if (MediaQuery.of(context).accessibleNavigation) {
      return child;
    }

    return ShowCaseWidget(
      blurValue: 0.1,
      onFinish: () {
        ref.read(desiredResponseExpansionProvider.notifier).clearExpansion(
              'onboarding-response',
            );
      },
      onComplete: null,
      onStart: (index, key) {},
      globalFloatingActionWidget: (showcaseContext) => FloatingActionWidget(
        left: MediaQuery.of(context).size.width > 864 ? 96 : 0,
        right: 0,
        bottom: MediaQuery.of(context).size.width > 864 ? 16 : 96,
        child: Center(
          child: ShowcaseNavigationButtons(
            showcaseContext: showcaseContext,
          ),
        ),
      ),
      builder: (context) => ForumShowcaseControlWidget(child: child),
    );
  }

  /// Initiates the showcase if it's the first visit
  static void initiateShowcase({
    required BuildContext context,
    required WidgetRef ref,
    required bool isFirstVisit,
  }) {
    // Prevent auto-start if accessibility is on
    if (MediaQuery.of(context).accessibleNavigation) return;

    final showcaseStarted = ref.watch(showcaseInProgressProvider);

    // Only start showcase if it's the first visit and showcase hasn't already started
    if (isFirstVisit && !showcaseStarted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(showcaseStateProvider.notifier).startShowcase();

        if (context.mounted) {
          ShowCaseWidget.of(context).startShowCase(
            ShowcaseStep.allShowcaseKeys,
          );
        }
      });
    }
  }
}

Widget wrapWithShowcase({
  required BuildContext context,
  WidgetRef? ref,
  required GlobalKey showcaseKey,
  required Widget child,
  required String title,
  required String description,
  BorderRadius? targetBorderRadius,
  ShapeBorder targetShapeBorder = const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
  EdgeInsets? targetPadding,
}) {
  // HARD DISABLE: If screen reader is detected, return child immediately
  // so it is not registered as a target.
  if (MediaQuery.of(context).accessibleNavigation) {
    return child;
  }

  return Consumer(
    child: child,
    builder: (context, ref, _) => Showcase(
      onBarrierClick: () {
        ref.read(showcaseStateProvider.notifier).nextStep();
      },
      onTargetLongPress: () {},
      onTargetClick: () {
        ref.read(showcaseStateProvider.notifier).nextStep();
      },
      disposeOnTap: false,
      overlayOpacity: 0.5,
      targetPadding: targetPadding ?? const EdgeInsets.all(0),
      key: showcaseKey,
      title: title,
      description: description,
      targetBorderRadius: targetBorderRadius,
      targetShapeBorder: targetShapeBorder,
      tooltipBackgroundColor: AppTheme.offWhite,
      descriptionPadding: const EdgeInsets.only(top: 4),
      textColor: AppTheme.lightBlueGrey,
      child: child,
    ),
  );
}

class ShowcaseNavigationButtons extends ConsumerWidget {
  final BuildContext showcaseContext;

  const ShowcaseNavigationButtons({
    super.key,
    required this.showcaseContext,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get the current showcase state to determine which buttons to show
    final showcaseState = ShowCaseWidget.of(showcaseContext);

    final currentKey = showcaseState.getCurrentActiveShowcaseKey;
    final isFirstShowcaseStep = currentKey == newPostButtonKey;
    final isLastShowcaseStep = currentKey == replyKey;

    // Determine the current index in the showcase sequence
    final currentIndex = showcaseState.activeWidgetId;

    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: ElevatedButton(
                onPressed: isFirstShowcaseStep
                    ? null
                    : () {
                        ref.read(showcaseStateProvider.notifier).previousStep();
                      },
                onLongPress: isFirstShowcaseStep ? null : () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.lightBlueGrey,
                  padding: const EdgeInsets.all(0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  ShowcaseStep.count,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Container(
                      height: 12,
                      width: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == currentIndex
                            ? Colors.white
                            : Colors.grey.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 24,
              height: 24,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(showcaseStateProvider.notifier).nextStep();
                },
                onLongPress: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isLastShowcaseStep ? AppTheme.darkGreen : Colors.white,
                  foregroundColor: AppTheme.lightBlueGrey,
                  padding: const EdgeInsets.all(0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                ),
                child: Icon(
                  isLastShowcaseStep
                      ? Icons.check
                      : Icons.arrow_forward_rounded,
                  size: 20,
                  color: isLastShowcaseStep ? Colors.white : null,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            ref.read(showcaseStateProvider.notifier).endShowcase();
          },
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.lightRed,
          ),
          child: const Text(
            'Skip',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
