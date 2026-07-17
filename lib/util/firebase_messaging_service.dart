import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/pages/emergency/service/emergency_push_service.dart';
import 'package:peer_support_mlmv/pages/emergency/service/emergency_stream_invite_service.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:peer_support_mlmv/util/notification_routing.dart';
import 'package:peer_support_mlmv/util/web_fcm_notification.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream_chat;
import 'dart:developer' as developer;
import 'package:universal_html/html.dart' as html;

FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

bool _notificationCallbacksRegistered = false;

final firebaseMessagingServiceProvider =
    FutureProvider<FirebaseMessagingService>((ref) async {
  final service = await FirebaseMessagingService.create();
  ref.listen(
    streamClientProvider.future,
    (_, streamClient) async {
      service.handleStreamLogin(streamChatClient: await streamClient);
    },
    fireImmediately: true,
  );
  return service;
});

Future<void> setupNotificationCallback({
  required void Function(ChatId) handleChatMessage,
  void Function(String? sessionId)? handleEmergencyChat,
}) async {
  if (_notificationCallbacksRegistered) {
    return;
  }
  _notificationCallbacksRegistered = true;

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true, // Required to display a heads up notification
    badge: true,
    sound: true,
  );

  void routeFromMessage(RemoteMessage message) {
    final data = message.data.map(
      (key, value) => MapEntry(key, value?.toString() ?? ''),
    );

    if (isEmergencyNotificationData(data)) {
      handleEmergencyChat?.call(
        emergencySessionIdFromNotificationData(data),
      );
      return;
    }

    final chatId = tryChatIdFromNotificationChannelId(data['channel_id']);
    if (chatId != null) {
      handleChatMessage(chatId);
    }
  }

  // Get any messages which caused the application to open from
  // a terminated state.
  RemoteMessage? initialMessage =
      await FirebaseMessaging.instance.getInitialMessage();

  if (initialMessage != null) {
    routeFromMessage(initialMessage);
  }

  FirebaseMessaging.onMessageOpenedApp.listen(routeFromMessage);

  await setupLocalNotificationCallback(
    handleChatMessage: handleChatMessage,
    handleEmergencyChat: handleEmergencyChat,
  );
}

const _emergencyChatPayloadPrefix = 'emergency_chat:';

String emergencyChatInvitePayload(String sessionId) =>
    '$_emergencyChatPayloadPrefix$sessionId';

bool isEmergencyChatInvitePayload(String payload) =>
    payload.startsWith(_emergencyChatPayloadPrefix);

Future<void> setupLocalNotificationCallback({
  required void Function(ChatId) handleChatMessage,
  void Function(String? sessionId)? handleEmergencyChat,
}) async {
  var initializationSettingsAndroid =
      const AndroidInitializationSettings('@mipmap/app_icon');
  var initializationSettingsIOS = const DarwinInitializationSettings();
  var initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  void routeFromPayload(String? payload) {
    if (payload == null) return;
    if (isEmergencyChatInvitePayload(payload)) {
      handleEmergencyChat?.call(
        payload.substring(_emergencyChatPayloadPrefix.length),
      );
      return;
    }
    if (isEmergencyNotificationChannelId(payload)) {
      handleEmergencyChat?.call(null);
      return;
    }
    final chatId = tryChatIdFromNotificationChannelId(payload);
    if (chatId != null) {
      handleChatMessage(chatId);
    }
  }

  await _flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (response) async {
      developer.log('Notification tap: app launching from background state.');
      routeFromPayload(response.payload);
    },
  );

  final NotificationAppLaunchDetails? notificationAppLaunchDetails =
      await _flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
  if (notificationAppLaunchDetails?.didNotificationLaunchApp == true) {
    developer.log('Notification tap: app launching from terminated state.');
    routeFromPayload(
      notificationAppLaunchDetails!.notificationResponse!.payload,
    );
  }
}

// ChatId? tryParseNotificationPayload(String payload) {
//   try {
//     final Map<String, dynamic> payloadMap =
//         json.decode(payload) as Map<String, dynamic>;
//     final String channelId = payloadMap["channel_id"] as String;
//     return chatIdFromChannelId(channelId);
//   } catch (e) {
//     developer.log('Failed to parse notification payload: $e');
//     return null;
//   }
// }

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  developer.log("Ignoring background message: ${message.data}");
  // encodeToNotification(message);
}

/// Shows a local notification for FCM messages received while the app is open.
/// Emergency live chat invites use Stream channels `emergency-<sessionId>` or
/// legacy [type=emergency_chat]. Emergency chat messages themselves do not send FCM pushes.
void showForegroundNotification(RemoteMessage message) {
  final data = message.data.map(
    (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
  );
  final isEmergency = isEmergencyNotificationData(data);

  final title = message.notification?.title ??
      (isEmergency ? 'Emergency live chat' : 'New message');
  final body = message.notification?.body ??
      (isEmergency ? 'Tap to join the live chat.' : 'You have a new message');

  if (kIsWeb) {
    unawaited(
      showWebPushNotification(title: title, body: body, data: data),
    );
    return;
  }

  if (isEmergency) {
    final sessionId = emergencySessionIdFromNotificationData(data) ?? '';
    _showNotification(
      title,
      body,
      emergencyChatInvitePayload(sessionId),
      isEmergencyInvite: true,
    );
    return;
  }

  final channelId = data['channel_id'];
  if (channelId != null && channelId.isNotEmpty) {
    _showNotification(
      title,
      body,
      channelId,
      isEmergencyInvite: isEmergencyInviteStreamChannelId(channelId),
    );
  }
}

void _handleStreamEmergencyInviteMessage({
  required stream_chat.Message message,
  required String channelId,
  required String? currentUserId,
}) {
  if (currentUserId != null && message.user?.id == currentUserId) return;
  if (!isEmergencyInviteStreamChannelId(channelId)) return;

  final sessionId = emergencySessionIdFromNotificationData({
        'channel_id': channelId,
        'session_id': message.extraData['session_id']?.toString() ?? '',
      }) ??
      '';

  final data = <String, String>{
    'channel_id': channelId,
    if (sessionId.isNotEmpty) 'session_id': sessionId,
  };

  final title = 'Emergency live chat';
  final body = message.text ?? 'Tap to join the live chat.';

  if (kIsWeb) {
    unawaited(showWebPushNotification(title: title, body: body, data: data));
    return;
  }

  _showNotification(
    title,
    body,
    emergencyChatInvitePayload(sessionId),
    isEmergencyInvite: true,
  );
}

Future<void> _showNotification(
  String title,
  String body,
  String payload, {
  bool isEmergencyInvite = false,
}) async {
  final String channelId = isEmergencyInvite ? 'emergency_chat' : '0';
  final String channelName =
      isEmergencyInvite ? 'Emergency live chat' : 'messages';

  var androidPlatformChannelSpecifics = AndroidNotificationDetails(
    channelId,
    channelName,
    importance: Importance.max,
    priority: Priority.high,
    ticker: 'ticker',
    icon: '@mipmap/app_icon',
  );
  var platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
  );

  await _flutterLocalNotificationsPlugin.show(
    0,
    title,
    body,
    platformChannelSpecifics,
    payload: payload,
  );

  developer.log(
    '[firebase_messaging_service.dart] Background notification shown: $title, $body, $payload',
  );
}

class FirebaseMessagingService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<String?>? _tokenSubscription;
  StreamSubscription<stream_chat.Event>? _streamMessageSubscription;

  static Future<FirebaseMessagingService> create() async {
    final service = FirebaseMessagingService._();
    await service._initialize();
    return service;
  }

  FirebaseMessagingService._();

  Future<void> _initialize() async {
    developer.log(
      '[FirebaseMessagingService] Initialization started',
    );

    await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    developer.log(
      '[FirebaseMessagingService] Permissions requested',
    );

    await logFcmTokenForTesting();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      developer.log("Received foreground message: ${message.data}");
      showForegroundNotification(message);
    });

    developer.log(
      '[FirebaseMessagingService] Foreground message handler registered',
    );

    //we now only use notification payloads
    // if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android)) {
    //   FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    //   developer.log(
    //     '[FirebaseMessagingService] Background message handler registered',
    //   );
    // }

    developer.log(
      '[FirebaseMessagingService] Initialization completed',
    );
  }

  void handleStreamLogin({required stream_chat.StreamChatClient streamChatClient}) async {
    _tokenSubscription?.cancel();
    _streamMessageSubscription?.cancel();

    _streamMessageSubscription =
        streamChatClient.on(stream_chat.EventType.messageNew).listen((event) {
      final message = event.message;
      final channelId = event.cid?.split(':').last;
      if (message == null || channelId == null) return;

      _handleStreamEmergencyInviteMessage(
        message: message,
        channelId: channelId,
        currentUserId: streamChatClient.state.currentUser?.id,
      );
    });

    void addDeviceToStreamBackend(String? token) async {
      if (token != null && streamChatClient.state.currentUser != null) {
        developer.log(
          '[firebase_messaging_service.dart] FCM Token: $token',
        );
        await streamChatClient.addDevice(
          token,
          stream_chat.PushProvider.firebase,
          pushProviderName: 'peer-support-mlmv',
        );
        developer.log(
          '[firebase_messaging_service.dart] FCM Token registered with Stream Chat',
        );
      } else if (token != null) {
        developer.log(
          '[firebase_messaging_service.dart] Skipping token registration: user not connected',
        );
      }
    }

    if (kIsWeb) {
      try {
        developer.log('[firebase_messaging_service.dart] Waiting for ServiceWorker to become active...');
        await html.window.navigator.serviceWorker?.ready;
        developer.log('[firebase_messaging_service.dart] ServiceWorker is active.');
      } catch (e) {
        developer.log('[firebase_messaging_service.dart] Error waiting for ServiceWorker: $e');
      }
    }

    final token = await _messaging.getToken(
      vapidKey: kIsWeb
          ? 'BCqc1MHYo0YZpccHlp5HHghrOX1pLCa-IbrzBADvKKeHWn3k9SHahl0swTq-zeBeB5FbFao2T19yJXHmp2gnIc0'
          : null,
    );

    addDeviceToStreamBackend(token);

    _tokenSubscription =
        _messaging.onTokenRefresh.listen(addDeviceToStreamBackend);
  }

  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      developer.log(
        'Token deleted successfully',
      );
      // Implement logic to inform your server about the token deletion
    } catch (e) {
      developer.log(
        'Failed to delete token',
        error: e,
      );
    }
  }
}
