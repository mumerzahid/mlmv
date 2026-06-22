import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Prints full payloads without Flutter's ~800 char [debugPrint] truncation.
void debugLogFull(String label, Object? value) {
  if (!kDebugMode) return;

  try {
    final encoded = value == null
        ? 'null'
        : value is String
            ? value
            : const JsonEncoder.withIndent('  ').convert(value);
    debugPrint('$label (${encoded.length} chars):');
    const chunkSize = 800;
    for (var i = 0; i < encoded.length; i += chunkSize) {
      final end =
          i + chunkSize < encoded.length ? i + chunkSize : encoded.length;
      debugPrint(encoded.substring(i, end));
    }
  } catch (e) {
    debugPrint('$label (encode error: $e): $value');
  }
}
