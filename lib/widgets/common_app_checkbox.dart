import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class CommonAppCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;
  final String semanticLabel;
  final Color? activeColor;
  final Color checkColor;

  const CommonAppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.activeColor,
    this.checkColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Checkbox(
      semanticLabel: semanticLabel,
      value: value,
      onChanged: onChanged,
      activeColor: activeColor ?? AppTheme.emergencyPlanColor,
      checkColor: checkColor,
      visualDensity: VisualDensity.standard,
    );
  }
}
