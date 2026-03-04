import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'dart:developer' as developer;

FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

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

Future<void> setupNotificationCallback(
  void Function(ChatId) handleChatMessage,
) async {
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true, // Required to display a heads up notification
    badge: true,
    sound: true,
  );
  // Get any messages which caused the application to open from
  // a terminated state.
  RemoteMessage? initialMessage =
      await FirebaseMessaging.instance.getInitialMessage();

  // If the message also contains a data property with a "type" of "chat",
  // navigate to a chat screen
  if (initialMessage != null) {
    handleChatMessage(chatIdFromFCM(initialMessage));
  }

  // Also handle any interaction when the app is in the background via a
  // Stream listener
  FirebaseMessaging.onMessageOpenedApp
      .listen((m) => handleChatMessage(chatIdFromFCM(m)));

  setupLocalNotificationCallback(handleChatMessage);
}

ChatId chatIdFromFCM(RemoteMessage message) =>
    chatIdFromChannelId(message.data['channel_id'] as String);

Future<void> setupLocalNotificationCallback(
  void Function(ChatId) handleChatMessage,
) async {
  var initializationSettingsAndroid =
      const AndroidInitializationSettings('@mipmap/app_icon');
  var initializationSettingsIOS = const DarwinInitializationSettings();
  var initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  await _flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (response) async {
      developer.log('Notification tap: app launching from background state.');
      handleChatMessage(chatIdFromChannelId(response.payload!));
    },
  );

  final NotificationAppLaunchDetails? notificationAppLaunchDetails =
      await _flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
  if (notificationAppLaunchDetails?.didNotificationLaunchApp == true) {
    developer.log('Notification tap: app launching from terminated state.');
    handleChatMessage(
      chatIdFromChannelId(
        notificationAppLaunchDetails!.notificationResponse!.payload!,
      ),
    );
    // handleNotificationResponse(
    //   notificationAppLaunchDetails!.notificationResponse!,
    // );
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

void encodeToNotification(RemoteMessage message) {
  if (message.data.isNotEmpty) {
    _showNotification(
      message.notification!.title!,
      message.notification!.body!,
      chatIdFromFCM(message).channel_id,
    );
  }
}

Future<void> _showNotification(
  String title,
  String body,
  String payload,
) async {
  const String channelId = '0';
  const String channelName = 'messages';

  var androidPlatformChannelSpecifics = const AndroidNotificationDetails(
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

    ///ios handles foreground messages by default
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        developer.log("Received foreground message: ${message.data}");
        encodeToNotification(message);
      });

      developer.log(
        '[FirebaseMessagingService] Foreground message handler registered',
      );
    }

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

  void handleStreamLogin({required StreamChatClient streamChatClient}) async {
    _tokenSubscription?.cancel();

    void addDeviceToStreamBackend(String? token) async {
      if (token != null && streamChatClient.state.currentUser != null) {
        developer.log(
          '[firebase_messaging_service.dart] FCM Token: $token',
        );
        await streamChatClient.addDevice(
          token,
          PushProvider.firebase,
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
