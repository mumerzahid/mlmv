import 'package:flutter/material.dart';

class IconFilterChip extends StatelessWidget {
  const IconFilterChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final Widget icon;
  final Widget label;
  final bool selected;
  final void Function(bool) onSelected;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: FilterChip(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        selected: selected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [icon, const SizedBox(width: 4), label],
        ),
        onSelected: onSelected,
      ),
    );
  }
}
