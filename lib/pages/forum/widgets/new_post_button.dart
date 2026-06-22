import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/auth/QuickAuthWidget.dart';
import 'package:peer_support_mlmv/pages/forum/widgets/new_post_dialog.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/DefaultScaffold.dart';

/// Shows the new post dialog with authentication check
void showNewPostDialogWithAuth(BuildContext context, WidgetRef ref) {
  showQuickAuthDialogOrElse(
    context,
    ref,
    () {
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const NewPostDialog();
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      );
    },
    action: context.l10n.create_new_post_action,
  );
}

class NewPostButton extends ConsumerWidget {
  const NewPostButton({
    super.key,
    this.inScaffold = false,
    // this.scrollOpacity = 1.0,
  });

  final bool inScaffold;
  // final double scrollOpacity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scrollOpacity = ref.watch(fabOpacityProvider);

    final Widget buttonContent;

    if (inScaffold) {
      // Icon-only button when in scaffold
      buttonContent = SizedBox(
        width: 48,
        height: 48,
        child: FloatingActionButton(
          heroTag: 'newPostFab',
          hoverColor: context.theme.hoverColor,
          backgroundColor: context.theme.colorScheme.surface,
          foregroundColor: context.theme.colorScheme.onSurface,
          onPressed: () => showNewPostDialogWithAuth(context, ref),
          child: const Icon(Icons.add),
        ),
      );
    } else {
      // Extended button with text when not in scaffold
      buttonContent = SizedBox(
        height: 48,
        child: FloatingActionButton.extended(
          heroTag: 'newPostFabExtended',
          backgroundColor: context.theme.colorScheme.surface,
          foregroundColor: context.theme.colorScheme.onSurface,
          onPressed: () => showNewPostDialogWithAuth(context, ref),
          icon: const Icon(Icons.add),
          label: const Text("Create Post"),
        ),
      );
    }

    final button = ButtonSemantics(
      label: context.l10n.create_new_post_label,
      action: context.l10n.create_new_post_action,
      onTap: () => showNewPostDialogWithAuth(context, ref),
      child: buttonContent,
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
