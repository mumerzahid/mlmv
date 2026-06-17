import 'dart:io';

import 'package:flutter/widgets.dart';

Widget buildLocalFileImage(
  String path, {
  BoxFit fit = BoxFit.cover,
  String? semanticLabel,
}) {
  return Image.file(
    File(path),
    fit: fit,
    semanticLabel: semanticLabel,
  );
}
