import 'package:flutter/material.dart';

class CustomPopupMenuItem<T> extends PopupMenuItem<T> {
  const CustomPopupMenuItem({super.key, required super.child});

  @override
  PopupMenuItemState<T, PopupMenuItem<T>> createState() {
    return CustomPopupMenuItemState();
  }
}

class CustomPopupMenuItemState<T>
    extends PopupMenuItemState<T, CustomPopupMenuItem<T>> {
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return widget.child!;
  }
}
