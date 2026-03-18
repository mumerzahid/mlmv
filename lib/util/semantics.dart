import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

SemanticsProperties buttonSemantics({
  required String label,
  String? action,
  VoidCallback? onTap,
  bool? selected,
}) =>
    SemanticsProperties(
      label: label,
      button: true,
      onTap: onTap,
      selected: selected,
      hintOverrides: SemanticsHintOverrides(onTapHint: action),
    );

class NavigationScopeSemantics extends Semantics {
  NavigationScopeSemantics({
    super.key,
    required super.child,
    required String label,
  }) : super(scopesRoute: true, explicitChildNodes: true);
}

class ButtonSemantics extends StatelessWidget {
  final Widget child;
  final String label;
  final VoidCallback onTap;
  final String? action;
  final bool? selected;

  const ButtonSemantics({
    super.key,
    required this.child,
    required this.label,
    required this.onTap,
    this.action,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics.fromProperties(
      excludeSemantics: true,
      properties: buttonSemantics(
        label: label,
        action: action,
        selected: selected,
        onTap: onTap,
      ),
      child: Tooltip(
        message: label,
        child: Align(
          alignment: Alignment.center,
          widthFactor: 1.0,
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 48.0,
              minHeight: 48.0,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class ContainerSemantics extends Semantics {
  ContainerSemantics({super.label, required super.child, super.key})
      : super(container: true, explicitChildNodes: true);
}
