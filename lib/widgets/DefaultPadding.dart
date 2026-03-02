import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class DefaultPadding extends Padding {
  const DefaultPadding(
    Widget child, {
    super.key,
    super.padding = AppTheme.verticalPadding,
  }) : super(
          child: child,
        );
}
