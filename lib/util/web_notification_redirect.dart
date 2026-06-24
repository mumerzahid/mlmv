import 'package:flutter/foundation.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:universal_html/html.dart' as html;

/// Handles notification-click redirects posted by [firebase-messaging-sw.js].
void installWebNotificationRedirect({
  required Future<void> Function() navigateEmergency,
  required Future<void> Function(ChatId chatId) navigateChat,
}) {
  if (!kIsWeb) return;

  void handleMessage(dynamic raw) {
    final data = _readPostMessageData(raw);
    if (data == null) return;
    if (data['action'] != 'redirect-from-notificationclick') return;

    final url = data['url'];
    if (url == null || url.isEmpty) return;

    _routeNotificationUrl(
      url,
      navigateEmergency: navigateEmergency,
      navigateChat: navigateChat,
    );
  }

  html.window.onMessage.listen((event) => handleMessage(event.data));

  html.window.addEventListener('flutter-redirect', (event) {
    final customEvent = event as html.CustomEvent;
    final url = customEvent.detail as String?;
    if (url != null && url.isNotEmpty) {
      _routeNotificationUrl(
        url,
        navigateEmergency: navigateEmergency,
        navigateChat: navigateChat,
      );
    }
  });

  // Chrome delivers service worker client.postMessage here as well.
  html.window.navigator.serviceWorker?.addEventListener(
    'message',
    (event) => handleMessage((event as html.MessageEvent).data),
  );
}

Map<String, String>? _readPostMessageData(dynamic raw) {
  if (raw is! Map) return null;
  return raw.map(
    (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
  );
}

void _routeNotificationUrl(
  String url, {
  required Future<void> Function() navigateEmergency,
  required Future<void> Function(ChatId chatId) navigateChat,
}) {
  final uri = Uri.parse(url);

  if (uri.queryParameters['notification'] == 'emergency_chat' ||
      uri.path.startsWith('/emergency')) {
    navigateEmergency();
    return;
  }

  final path = _pathFromNotificationUri(uri);
  if (path == null) return;

  final chatMatch = RegExp(r'^/chats/(\d+)$').firstMatch(path);
  if (chatMatch != null) {
    final chatId = int.tryParse(chatMatch.group(1)!);
    if (chatId != null) {
      navigateChat(ChatId(chatId));
    }
  }
}

String? _pathFromNotificationUri(Uri uri) {
  if (uri.fragment.isNotEmpty) {
    final fragment = uri.fragment;
    return fragment.startsWith('/') ? fragment : '/$fragment';
  }

  final path = uri.path;
  if (path.isEmpty || path == '/') return null;
  return path;
}
