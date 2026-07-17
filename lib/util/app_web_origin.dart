import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_guest_invite_token.dart';

const productionAppWebOrigin = 'https://app.mylifemyvoice.org.nz';

/// Base URL for Flutter web routes (live chat join links, etc.).
///
/// - Release / profile: [productionAppWebOrigin] unless [APP_WEB_ORIGIN] is set.
/// - Debug on web: current origin (e.g. `http://localhost:12345`) so invite
///   links can be copied from logs and opened locally before deploy.
/// - Override anytime via `.env` or `--dart-define=APP_WEB_ORIGIN=...`.
String get appWebOrigin {
  const fromDefine = String.fromEnvironment('APP_WEB_ORIGIN');
  if (fromDefine.isNotEmpty) {
    return _stripTrailingSlash(fromDefine);
  }

  final fromDotenv = dotenv.env['APP_WEB_ORIGIN'];
  if (fromDotenv != null && fromDotenv.isNotEmpty) {
    return _stripTrailingSlash(fromDotenv);
  }

  if (kDebugMode && kIsWeb) {
    return _stripTrailingSlash(Uri.base.origin);
  }

  return productionAppWebOrigin;
}

String _stripTrailingSlash(String origin) =>
    origin.replaceAll(RegExp(r'/+$'), '');

/// Guest live chat invite URL.
///
/// Session id and contact name are packed into an opaque `i=` token so they
/// are not visible as plain query params.
String liveChatInviteJoinUrl(String sessionId, {String? name}) {
  final token = encodeGuestInviteToken(sessionId: sessionId, name: name);
  return Uri.parse('$appWebOrigin/emergency/guest')
      .replace(queryParameters: {'invite': token})
      .toString();
}
