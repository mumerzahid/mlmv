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
    return Semantics(
      label: "Live GPS tracking",
      value: value ? "On" : "Off",
      hint: value
          ? "tap to turn off live GPS tracking"
          : "tap to turn on live GPS tracking",
      button: true,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: activeColor,
      ),
    );
  }
}
