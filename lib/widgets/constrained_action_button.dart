import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

const double actionButtonMaxWidth = 420;
const double actionButtonMinHeight = 48;
const double actionButtonTopMargin = 16;

/// Keeps full-width action buttons on mobile while limiting stretch on web/wide layouts.
class ConstrainedActionButton extends StatelessWidget {
  const ConstrainedActionButton({
    super.key,
    required this.child,
    this.maxWidth = actionButtonMaxWidth,
    this.topMargin = actionButtonTopMargin,
    this.minHeight = actionButtonMinHeight,
  });

  final Widget child;
  final double maxWidth;
  final double topMargin;
  final double minHeight;

  bool _isWideLayout(BuildContext context) =>
      kIsWeb || MediaQuery.sizeOf(context).width > 600;

  @override
  Widget build(BuildContext context) {
    if (!_isWideLayout(context)) {
      return SizedBox(
        width: double.infinity,
        child: child,
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: topMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            minHeight: minHeight,
          ),
          child: child,
        ),
      ),
    );
  }
}
