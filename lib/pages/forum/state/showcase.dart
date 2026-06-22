import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/state/onboarding_provider.dart';
import 'package:peer_support_mlmv/pages/forum/state/post_expansion.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/responsive_thread_extension.dart';

/// Source of truth for the showcase state.
/// [ForumShowcaseControlWidget] will apply this state to the showcase overlay
/// This separation allows us to render things before the showcase overly changes
/// and override app state
class ShowcaseStateController extends Notifier<ShowcaseState> {
  ShowcaseStateController() : super();

  @override
  ShowcaseState build() {
    () async {
      final isFirstLaunch = await ref.watch(firstVisitProvider.future);
      if (isFirstLaunch && state is NoShowcase) {
        return state = ShowcaseInProgress(0);
      }
    }();

    return NoShowcase();
  }

  void startShowcase() {
    state = ShowcaseInProgress(0);
  }

  void nextStep() {
    if (state is ShowcaseInProgress) {
      final currentStep = (state as ShowcaseInProgress).currentStep;

      final newStep = currentStep + 1;

      if (newStep >= ShowcaseStep.count) {
        endShowcase();
        return;
      }

      state = ShowcaseInProgress(newStep);
    } else {
      throw Exception('Showcase is not in progress');
    }
  }

  void previousStep() {
    if (state is ShowcaseInProgress) {
      final currentStep = (state as ShowcaseInProgress).currentStep;

      if (currentStep > 0) {
        final newStep = currentStep - 1;
        state = ShowcaseInProgress(newStep);
      }
    } else {
      throw Exception('Showcase is not in progress');
    }
  }

  void endShowcase() {
    debugPrint('Ending showcase');
    state = NoShowcase();
    ref.read(firstVisitProvider.notifier).markVisited();
  }
}

final showcaseStateProvider =
    NotifierProvider<ShowcaseStateController, ShowcaseState>(
  ShowcaseStateController.new,
);

final showcaseInProgressProvider =
    Provider<bool>((ref) => ref.watch(showcaseStateProvider).isInProgress);

///If the showcase is in a state that requires a custom post expansion, this computes that value.
///If the showcase does not require a custom post expansion, this returns null.
final showcasePostExpansionOverride =
    StateNotifierProvider<PostExpansionNotifier, PostExpansionState>((ref) {
  final state = ref.watch(showcaseStateProvider);

  return switch (state) {
    // Override the showcase if showcase in progress
    ShowcaseInProgress p => PostExpansionNotifier.fromState(
        PostExpansionState(
          // Override the postExpansion state based on the current showcase step
          expansionStates: switch (p.currentShowcaseStep) {
            ShowcaseStep.comment ||
            ShowcaseStep.responseExpansion ||
            ShowcaseStep.reply =>
              {'onboarding-post': true},
            _ => {}
          },
        ),
      ),
    // Forward on the regular postExpansionProvider if not in showcase
    _ => PostExpansionNotifier()
  };
});

///If the showcase is in a state that requires a custom response expansion, this computes that value.
///If the showcase does not require a custom response expansion, this returns null.
final showcaseResponseExpansionOverride =
    StateNotifierProvider<ResponseExpansionNotifier, ResponseExpansionState>(
        (ref) {
  final state = ref.watch(showcaseStateProvider);

  return switch (state) {
    // Override the showcase if showcase in progress
    ShowcaseInProgress p => ResponseExpansionNotifier.fromState(
        ResponseExpansionState(
          // Override the postExpansion state based on the current showcase step
          expansionStates: switch (p.currentShowcaseStep) {
            ShowcaseStep.reply => {'onboarding-response': true},
            _ => {}
          },
        ),
      ),
    // Forward on the regular postExpansionProvider if not in showcase
    _ => ResponseExpansionNotifier()
  };
});
