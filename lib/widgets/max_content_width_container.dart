import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';

const BoxConstraints maxContentWidthContraints = BoxConstraints(
  maxWidth: AppTheme.maxContentWidth,
);

///Ensures child will not exceed [AppTheme.maxContentWidth]
///and is centered horizontally.
///But is still as wide as possible
class MaxWidthContent extends StatelessWidget {
  const MaxWidthContent(
    this.child, {
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: maxContentWidthContraints,
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
