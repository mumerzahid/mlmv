import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/forum/state/forum_state.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/DefaultScaffold.dart';

final collapseAllPostsProvider = StateProvider<bool>((ref) => false);

class RefreshButton extends ConsumerWidget {
  const RefreshButton({
    super.key,
    this.inScaffold = false,
    // this.scrollOpacity = 1.0,
  });

  final bool inScaffold;
  // final double scrollOpacity;

  void _onRefresh(WidgetRef ref) {
    if (inScaffold) {
      final controller = ref.read(forumScrollControllerProvider);
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
    ref.read(collapseAllPostsProvider.notifier).state =
        !ref.read(collapseAllPostsProvider);
    ref.read(forumProvider.notifier).refreshPosts();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scrollOpacity = ref.watch(fabOpacityProvider);

    final button = ButtonSemantics(
      label: inScaffold
          ? context.l10n.scroll_to_top_label
          : context.l10n.refresh_label,
      action: inScaffold
          ? context.l10n.scroll_to_top_action
          : context.l10n.refresh_action,
      onTap: () => _onRefresh(ref),
      child: SizedBox(
        width: 48,
        height: 48,
        child: IconButton(
          style: IconButton.styleFrom(
            shape: const CircleBorder(),
          ),
          icon: Icon(
            inScaffold ? Icons.arrow_upward : Icons.refresh,
            color: context.theme.colorScheme.onSurface,
          ),
          onPressed: () => _onRefresh(ref),
          padding: EdgeInsets.zero,
        ),
      ),
    );

    if (!inScaffold) {
      return button;
    }

    return AnimatedOpacity(
      opacity: scrollOpacity,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: scrollOpacity < 0.5,
        child: ExcludeFocus(excluding: scrollOpacity < 0.5, child: button),
      ),
    );
  }
}
