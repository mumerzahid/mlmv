import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class ExpandableButton extends HookWidget {
  ///The child widget that will be displayed when the button is not expanded
  final Widget child;

  ///The child widget that will be displayed when the button is expanded
  final Widget? expandedChild;
  final VoidCallback? onButtonTap;
  final Duration animationDuration;
  final bool? initialExpansion;

  ///The label for the semantics, will tell the user how they can expand
  final String? semanticLabel;
  final void Function(bool)? onExpansionChanged;

  ///Height of the widget
  final double height = kMinInteractiveDimension;

  ///Width of the expand button
  final double buttonWidth = kMinInteractiveDimension;

  ///Reusable widget for when you want to hide some content and allow the user to expand it
  ///
  ///Instructions:
  ///* Use inside a Material for a hoverable background
  ///* Use a stack around it to put elements above/behind
  ///
  ///Features:
  ///
  ///* Animated expansion
  ///* Inkwell around static element which activates [ExpandableButton.onButtonTap]
  ///* Semantics for expansion and elements
  const ExpandableButton({
    super.key,
    required this.child,
    this.expandedChild,
    this.onButtonTap,
    this.animationDuration = AppTheme.defaultAnimationDuration,
    this.initialExpansion,
    this.onExpansionChanged,
    this.semanticLabel,
    // this.innerPadding,
  });

  @override
  Widget build(BuildContext context) {
    final isExpanded = useState<bool>(initialExpansion ?? false);
    final controller = useAnimationController(
      duration: animationDuration,
      initialValue: isExpanded.value ? 1.0 : 0.0,
    );

    final isFullyClosed =
        useListenableSelector(controller, () => controller.value == 0);

    final curvedAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    void expand() {
      if (isExpanded.value) {
        controller.reverse();
      } else {
        controller.forward();
      }
      isExpanded.value = !isExpanded.value;
      onExpansionChanged?.call(isExpanded.value);
    }

    return Column(
      children: [
        Container(
          // padding: innerPadding,
          width: double.infinity,
          constraints: BoxConstraints(minHeight: height),
          child: Stack(
            fit: StackFit.passthrough,
            alignment: Alignment.centerRight,
            // mainAxisSize: MainAxisSize.max,
            children: [
              InkWell(
                onTap: onButtonTap,
                child: Semantics(
                  button: true,
                  child: Padding(
                    padding: EdgeInsets.only(right: buttonWidth),
                    child: child,
                  ),
                ),
              ),
              if (expandedChild != null)
                Positioned(
                  top: 0,
                  bottom: 0,
                  width: 64,
                  child: Semantics(
                    label: isExpanded.value
                        ? "Collapse $semanticLabel"
                        : "Expand $semanticLabel",
                    button: true,
                    onTap: expand,
                    child: ExcludeSemantics(
                      child: IconButton(
                        splashRadius: 48,
                        padding: EdgeInsets.zero,
                        icon: Container(
                          constraints: BoxConstraints(minWidth: buttonWidth),
                          child: RotationTransition(
                            turns: Tween(begin: 0.0, end: 0.5)
                                .animate(curvedAnimation),
                            child: const Icon(Icons.arrow_drop_down),
                          ),
                        ),
                        onPressed: expand,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (!isFullyClosed)
          SizeTransition(
            sizeFactor: curvedAnimation,
            child: expandedChild,
          ),
      ],
    );
  }
}
