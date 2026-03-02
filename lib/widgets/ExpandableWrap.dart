import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class Expandable extends HookWidget {
  const Expandable({super.key, required this.buildChild});

  final Widget Function(bool, void Function(bool)) buildChild;

  @override
  Widget build(BuildContext context) {
    final expanded = useState(false);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: buildChild(
            expanded.value,
            (newState) => expanded.value = newState,
          ),
        ),
        ElevatedButton(
          style: AppTheme.iconButtonStyle,
          onPressed: () => expanded.value = !expanded.value,
          child: Semantics(
            label: "Expand",
            child: Icon(
              expanded.value ? Icons.expand_less : Icons.expand_more,
              size: 32,
            ),
          ),
        ),
      ],
    );
  }
}
