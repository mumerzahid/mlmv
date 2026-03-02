import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:universal_html/html.dart' as html;

class BigBackButton extends StatelessWidget {
  const BigBackButton({
    super.key,
    this.iconSize = 24.0,
    this.onBackPressed,
  });

  final double iconSize;
  final VoidCallback? onBackPressed;

  Future<void> _handleBack(BuildContext context) async {
    if (onBackPressed != null) {
      onBackPressed!();
      return;
    }

    if (kIsWeb) {
      // First check if there's a Flutter route to pop
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        // If no Flutter routes, check browser history
        final currentPath = html.window.location.pathname;
        html.window.history.back();

        // Wait a brief moment to see if the URL actually changed
        await Future<void>.delayed(const Duration(milliseconds: 100));

        // If we're still on the same URL, we might need to force a pop
        if (currentPath == html.window.location.pathname) {
          // As a last resort, try to pop the current route
          Navigator.maybePop(context);
        }
      }
    } else {
      // For non-web platforms, simply use the Navigator
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: iconSize,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      padding: EdgeInsets.all(iconSize * 2 / 3),
      color: Theme.of(context).colorScheme.onSurface,
      icon: const BackButtonIcon(),
      onPressed: () => _handleBack(context),
    );
  }
}
