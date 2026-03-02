import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

TextEditingController useUpdatingTextEditingController(String data) {
  final controller = useTextEditingController(text: data);

  useEffect(
    () {
      if (controller.value.text != data) {
        controller.text = data;
      }
      return null;
    },
    [data],
  );

  return controller;
}
