import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/forum/model/showcase.dart';
import 'package:peer_support_mlmv/pages/forum/state/showcase.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:showcaseview/showcaseview.dart';

class TourButton extends ConsumerWidget {
  const TourButton({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void startTour() {
      ref.read(showcaseStateProvider.notifier).startShowcase();
      // ref
      //     .read(postExpansionProvider.notifier)
      //     .setExpansion('onboarding-post', false);
      // ref.read(desiredResponseExpansionProvider.notifier).clearExpansion(
      //       'onboarding-response',
      //     );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ShowCaseWidget.of(context).startShowCase(ShowcaseStep.allShowcaseKeys);
      });
    }

    return ButtonSemantics(
      label: context.l10n.tour_label,
      action: context.l10n.tour_action,
      onTap: startTour,
      child: SizedBox(
        width: 48,
        height: 48,
        child: IconButton(
          style: IconButton.styleFrom(
            shape: const CircleBorder(),
          ),
          icon: Icon(
            Icons.question_mark,
            color: context.theme.colorScheme.onSurface,
          ),
          onPressed: startTour,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
