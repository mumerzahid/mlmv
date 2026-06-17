import 'package:flutter/material.dart';

class CommonSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;

  const CommonSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    // Avoid Semantics(button: true) around Switch — on web it creates a
    // duplicate hit target and causes missed or double taps.
    return Semantics(
      label: 'Live GPS tracking',
      toggled: value,
      hint: value
          ? 'tap to turn off live GPS tracking'
          : 'tap to turn on live GPS tracking',
      child: SizedBox(
        width: 56,
        height: 48,
        child: Center(
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: activeColor,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            mouseCursor: SystemMouseCursors.click,
          ),
        ),
      ),
    );
  }
}
