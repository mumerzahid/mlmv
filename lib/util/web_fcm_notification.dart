import 'package:flutter/foundation.dart';
import 'package:universal_html/html.dart' as html;

/// Shows a browser notification via the FCM service worker (web only).
Future<void> showWebPushNotification({
  required String title,
  required String body,
  required Map<String, String> data,
}) async {
  if (!kIsWeb) return;

  final controller = html.window.navigator.serviceWorker?.controller;
  if (controller != null) {
    controller.postMessage({
      'action': 'show-notification',
      'title': title,
      'body': body,
      'data': data,
    });
  }
}
