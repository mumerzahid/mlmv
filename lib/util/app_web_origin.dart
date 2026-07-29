import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_guest_invite_token.dart';

const productionAppWebOrigin = 'https://app.mylifemyvoice.org.nz';
const emergencyTrackingWebOrigin = 'https://peer-support-mlmv.web.app';

/// Ensures outbound alert links are absolute HTTPS URLs (required for SMS taps).
String ensureHttpsUrl(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return trimmed;
  if (trimmed.startsWith('https://')) return trimmed;
  if (trimmed.startsWith('http://')) {
    return 'https://${trimmed.substring('http://'.length)}';
  }
  return 'https://$trimmed';
}

String normalizeWebOrigin(String origin) {
  final stripped = _stripTrailingSlash(origin.trim());
  if (stripped.isEmpty) return productionAppWebOrigin;
  return ensureHttpsUrl(stripped);
}

/// Live GPS map link included in SMS/email alerts.
String emergencyTrackingUrl(String sessionId) =>
    '$emergencyTrackingWebOrigin/track.html?id=$sessionId';

/// Base URL for Flutter web routes (live chat join links, etc.).
///
/// - Release / profile: [productionAppWebOrigin] unless [APP_WEB_ORIGIN] is set.
/// - Debug on web: current origin (e.g. `http://localhost:12345`) so invite
///   links can be copied from logs and opened locally before deploy.
/// - Override anytime via `.env` or `--dart-define=APP_WEB_ORIGIN=...`.
String get appWebOrigin {
  const fromDefine = String.fromEnvironment('APP_WEB_ORIGIN');
  if (fromDefine.isNotEmpty) {
    return normalizeWebOrigin(fromDefine);
  }

  final fromDotenv = dotenv.env['APP_WEB_ORIGIN'];
  if (fromDotenv != null && fromDotenv.isNotEmpty) {
    return normalizeWebOrigin(fromDotenv);
  }

  if (kDebugMode && kIsWeb) {
    return normalizeWebOrigin(Uri.base.origin);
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
  final token = encodeGuestInviteToken(
    sessionId: sessionId,
    // Always pack a name so guest chat never needs a name prompt.
    name: (name != null && name.trim().isNotEmpty) ? name.trim() : 'Guest',
  );
  return ensureHttpsUrl(
    Uri.parse('$appWebOrigin/emergency/guest')
        .replace(queryParameters: {'invite': token})
        .toString(),
  );
}
