import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:universal_html/html.dart' as html;

const _fcmWebVapidKey =
    'BCqc1MHYo0YZpccHlp5HHghrOX1pLCa-IbrzBADvKKeHWn3k9SHahl0swTq-zeBeB5FbFao2T19yJXHmp2gnIc0';

String _pushPlatform() {
  if (kIsWeb) return 'web';
  if (Platform.isAndroid) return 'android';
  if (Platform.isIOS) return 'ios';
  return 'unknown';
}

Future<String?> _fetchFcmToken() async {
  if (kIsWeb) {
    try {
      await html.window.navigator.serviceWorker?.ready;
    } catch (_) {}
  }
  return FirebaseMessaging.instance.getToken(
    vapidKey: kIsWeb ? _fcmWebVapidKey : null,
  );
}


/// Prints the device FCM token so you can paste it into Firebase Console
/// (Engage → Messaging → Send test message).
Future<String?> logFcmTokenForTesting() async {
  try {
    final token = await _fetchFcmToken();
    if (token == null || token.isEmpty) {
      debugPrint('[FCM] No token available. Allow notifications and retry.');
      return null;
    }
    _printFcmToken(token);
    return token;
  } catch (e) {
    debugPrint('[FCM] Failed to get token: $e');
    return null;
  }
}

void _printFcmToken(String token) {
  debugPrint('');
  debugPrint('========== FCM TOKEN (Firebase Console test) ==========');
  debugPrint(token);
  debugPrint('Platform: ${_pushPlatform()}');
  debugPrint(
    'Emergency invites use Stream channels (emergency-<sessionId>).',
  );
  debugPrint('=======================================================');
  debugPrint('');
}
