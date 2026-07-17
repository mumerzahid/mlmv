import 'package:accessibility_tools/accessibility_tools.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/chat.dart';
import 'package:peer_support_mlmv/state/fontSizeMode.dart';
import 'package:peer_support_mlmv/state/highContrastMode.dart';
import 'package:peer_support_mlmv/state/themeMode.dart';
import 'package:peer_support_mlmv/util/firebase_messaging_service.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:peer_support_mlmv/util/riverpod_logger.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_dashboard_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/service/emergency_invite_session_sync.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/chat.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/util/web_notification_redirect.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:stack_trace/stack_trace.dart' as stack_trace;
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream_chat;
import 'package:peer_support_mlmv/widgets/FocusHighlightOverlay.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:peer_support_mlmv/firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

final focusRect = ValueNotifier<Rect?>(null);

void main() async {
  // Configure Google Fonts to use preloaded fonts on web
  if (kIsWeb) {
    usePathUrlStrategy();
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  // Load environment variables from the project's `.env` file so they are
  // available at runtime via `dotenv.env` and via the getters in `util/env.dart`.
  await dotenv.load(fileName: '.env');

  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://087acdb7af3248d3b01162268b2aeb5a@o4505044766687232.ingest.sentry.io/4505044770029568';
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
      // We recommend adjusting this value in production.
      options.environment = kReleaseMode ? 'production' : 'development';
      options.tracesSampleRate = 1.0;
    },
    appRunner: () async {
      WidgetsFlutterBinding.ensureInitialized();
      // Ensure the Flutter widgets binding is initialized.

      // await initializeSupabase();

      // Some plugins or test code may initialize the default Firebase app
      // earlier. Try to use an existing default app first, otherwise
      // initialize one. There are race conditions where another initializer
      // might create the app between our check and initializeApp() — handle
      // that by catching the duplicate-app error and continuing.
      try {
        Firebase.app(); // throws if no default app
      } catch (err) {
        try {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        } catch (e) {
          final msg = e.toString();
          if (msg.contains('duplicate-app') || msg.contains('already exists')) {
            // Another initializer created the default app concurrently — that's fine.
          } else {
            rethrow;
          }
        }
      }

      // RemoteMessage? initialMessage =
      //     await FirebaseMessaging.instance.getInitialMessage();

      // setupLocalNotificationCallback();

      // Auto-enable accessibility for our Blind and Low Vision customers (see
      // https://docs.flutter.dev/development/accessibility-and-localization/accessibility#screen-readers).
      RendererBinding.instance.ensureSemantics();

      FocusManager.instance.addListener(() {
        final node = FocusManager.instance.primaryFocus;
        if (node != null && node.context != null) {
          final renderObject = node.context!.findRenderObject();
          if (renderObject is RenderBox && renderObject.hasSize) {
            focusRect.value = node.rect;
          }
        } else {
          focusRect.value = null;
        }
      });
      // context

      FlutterError.demangleStackTrace = (StackTrace stack) {
        if (stack is stack_trace.Trace) return stack.vmTrace;
        if (stack is stack_trace.Chain) return stack.terse.toTrace().vmTrace;
        return stack_trace.Trace.from(stack);
      };

      runApp(const WrapperApp(child: PeerSupportMaterialApp()));
    },
  );
}

class WrapperApp extends StatelessWidget {
  const WrapperApp({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      observers: [
        if (kDebugMode && DEBUG_RIVERPOD_LOGGER) ProviderLogger(),
      ],
      child: child,
    );
  }
}

// ignore: must_be_immutable
class PeerSupportMaterialApp extends HookConsumerWidget {
  const PeerSupportMaterialApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeSetting = ref.watch(themeProvider).value;
    final contrastSetting = ref.watch(contrastProvider).value;
    final fontSizeSetting = ref.watch(fontSizeProvider).value;

    ref.watch(firebaseMessagingServiceProvider);

    ref.listen(UserAuthNotifierProvider, (previous, next) {
      if (previous?.valueOrNull == null && next.valueOrNull != null) {
        syncEmergencyInviteContactOnLogin(ref);
      }
    });

    useEffect(
      () {
        Future<void> navigateWhenReady(void Function() navigate) async {
          await ref.read(currentUserIdProvider.future);
          await ref.read(streamClientProvider.future);
          navigate();
        }

        Future<void> navigateEmergencyWhenReady({String? sessionId}) async {
          await syncEmergencyInviteContactOnLogin(
            ref,
            sessionIdHint: sessionId,
            navigateIfRestricted: false,
          );
          ref.read(emergencyTabIndexProvider.notifier).state = 2;
          router.goTyped(NamedRoute.emergency);
        }

        setupNotificationCallback(
          handleChatMessage: (ChatId chatId) {
            navigateWhenReady(
              () => router.goTyped(
                NamedRoute.chat,
                params: [
                  ChatIdParam(chatId),
                ],
              ),
            );
          },
          handleEmergencyChat: (sessionId) =>
              navigateEmergencyWhenReady(sessionId: sessionId),
        );

        if (kIsWeb) {
          installWebNotificationRedirect(
            navigateEmergency: () => navigateEmergencyWhenReady(),
            navigateChat: (chatId) => navigateWhenReady(
              () => router.goTyped(
                NamedRoute.chat,
                params: [ChatIdParam(chatId)],
              ),
            ),
          );
        }

        if (kIsWeb) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final uri = Uri.base;
            final isGuestChat = uri.path == '/emergency/guest' ||
                uri.path.endsWith('/emergency/guest') ||
                uri.path == '/emergency/join' ||
                uri.path.endsWith('/emergency/join');
            if (isGuestChat) {
              // Standalone guest chat — do not redirect into authenticated emergency.
              return;
            }

            if (uri.queryParameters['notification'] == 'emergency_chat' ||
                uri.path.startsWith('/emergency')) {
              navigateEmergencyWhenReady();
              return;
            }

            final chatMatch =
                RegExp(r'^/chats/(\d+)$').firstMatch(uri.path);
            if (chatMatch != null) {
              final chatId = int.tryParse(chatMatch.group(1)!);
              if (chatId != null) {
                navigateWhenReady(
                  () => router.goTyped(
                    NamedRoute.chat,
                    params: [ChatIdParam(ChatId(chatId))],
                  ),
                );
              }
            }
          });
        }

        if (kDebugMode) {
          Future<void>(() async {
            await ref.read(UserAuthNotifierProvider.future);
            await debugPrintAllSupporters(ref);
          });
        }

        return;
      },
      const [],
    );

    Brightness brightnessMode = switch (themeSetting) {
      ThemeSetting.light => Brightness.light,
      ThemeSetting.dark => Brightness.dark,
      _ => MediaQuery.platformBrightnessOf(context),
    };

    bool highContrastMode = switch (contrastSetting) {
      ContrastSetting.normal => false,
      ContrastSetting.high => true,
      _ => MediaQuery.highContrastOf(context),
    };

    final textScaler = TextScaler.linear(
      switch (fontSizeSetting) {
        FontSizeSetting.large => 1.4,
        _ => 1.0,
      },
    );

    debugPrint(
      "Brightness: $brightnessMode, contrast: $highContrastMode, font size multiplier: $textScaler",
    );

    final theme = ThemeBuilder.buildTheme(
      brightnessMode,
      highContrast: highContrastMode,
    );
    // final theme = buildMaterial3Theme(brightnessMode, highContrastMode);

    final chatClient = ref.watch(rawStreamClientProvider);
    // final chatTheme = buildChatTheme(theme);
    final chatTheme = stream_chat.StreamChatThemeData.fromTheme(theme);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      showSemanticsDebugger: DEBUG_SEMANTICS,
      title: 'Peer Support - My Life My Voice',
      builder: (context, child) {
        Widget result = stream_chat.StreamChat(
          client: chatClient,
          streamChatThemeData: chatTheme,
          child: Stack(
            children: [
              MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                child: child ?? const SizedBox(),
              ),
              const FocusHighlightOverlay(),
            ],
          ),
        );

        if (DEBUG_ACCESSIBILITY) {
          result = AccessibilityTools(child: result);
        }

        return result;
      },
      localizationsDelegates: localisationDelegates,
      supportedLocales: supportedLocales,
      theme: theme,
      routerConfig: router,
    );
  }
}
