import 'package:flutter/material.dart';

class CustomIndicatorInkWell extends StatelessWidget {
  final Widget child;
  final Color hoverColor;
  final VoidCallback? onTap;
  final double width;
  final double height;

  const CustomIndicatorInkWell({
    super.key,
    required this.child,
    required this.hoverColor,
    this.onTap,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final hovered = ValueNotifier(false);

    return InkWell(
      onTap: onTap,
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(height / 2), // Creates a pill shape
      ),
      onHover: (isHovered) {
        hovered.value = isHovered;
      },
      child: ValueListenableBuilder(
        valueListenable: hovered,
        builder: (context, bool isHovered, child) {
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: isHovered ? hoverColor : Colors.transparent,
              borderRadius: BorderRadius.circular(height / 2),
            ),
            child: Center(child: child), // Center the child within the pill
          );
        },
        child: child,
      ),
    );
  }
}
