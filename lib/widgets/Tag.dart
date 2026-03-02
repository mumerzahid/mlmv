import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class CompactTagWidget extends StatelessWidget {
  const CompactTagWidget({
    super.key,
    required this.label,
    this.textStyle,
    this.highlighted = false,
  });
  final String label;
  final TextStyle? textStyle;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(
          width: highlighted ? 2 : 1,
          color: highlighted
              ? theme.colorScheme.secondary
              : theme.colorScheme.outline,
        ),
      ),
      child: Text(
        label,
        style: textStyle ?? context.labelStyle,
      ),
    );
  }
}
