import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

const String androidPackage = "org.mylifemyvoice.peersupport";
const String callbackScheme = 'org.mylifemyvoice.peersupport.auth';

String _getCallbackUrl() {
  if (kIsWeb) {
    // Always use app-root auth.html — nested routes like /emergency/join must
    // not produce /emergency/auth.html (Auth0 callback URL mismatch).
    return Uri(
      host: Uri.base.host,
      scheme: Uri.base.scheme,
      port: Uri.base.port,
      userInfo: Uri.base.userInfo,
      path: '/auth.html',
    ).toString();
  } else {
    return '$callbackScheme://callback';
  }
}

Uri makeAuthUrl(Map<String, String> params) =>
    Uri.https(AUTH0_ORIGIN, '/authorize', {
      'response_type': 'token',
      'client_id': AUTH0_CLIENT_ID,
      'audience': HASURA_URL,
      'redirect_uri': _getCallbackUrl(),
      'state': 'teststate',
      ...params,
    });

Uri makeLogoutUrl() => Uri.https(AUTH0_ORIGIN, '/v2/logout', {
      'client_id': AUTH0_CLIENT_ID,
      'returnTo': _getCallbackUrl(),
    });

String _decodeBase64(String str) {
  String output = str.replaceAll('-', '+').replaceAll('_', '/');

  switch (output.length % 4) {
    case 0:
      break;
    case 2:
      output += '==';
      break;
    case 3:
      output += '=';
      break;
    default:
      throw Exception('Illegal base64url string!"');
  }

  return utf8.decode(base64Url.decode(output));
}

class UserAuth {
  final String token;
  final String stream_user_token;
  final DateTime expiry;
  final UserId user_id;
  final bool is_mod;
  final bool is_admin;
  final bool is_emergency_contact_only;

  UserAuth({
    required this.token,
    required String user_id,
    required this.expiry,
    required this.stream_user_token,
    required this.is_mod,
    required this.is_admin,
    this.is_emergency_contact_only = false,
  }) : user_id = UserId(user_id);

  Map<String, String> get authHeaders => {
        'Authorization': 'Bearer $token',
      };

  @override
  String toString() {
    return 'UserAuth{token: $token, auth_id: $user_id, expiry: $expiry, stream_user_token: $stream_user_token, is_mod: $is_mod, is_admin: $is_admin}';
  }

  bool isValid() => DateTime.now().isBefore(expiry);
}

UserAuth userAuthFromToken(String token) {
  final jwt = json.decode(_decodeBase64(token.split('.')[1]));
  final claims = jwt['https://hasura.io/jwt/claims'];

  debugPrint("JWT Claims: $claims");

  final authId = claims['x-hasura-user-id'] as String;
  final isModStr = claims['x-hasura-is-mod'];
  final isMod = isModStr == 'true' || isModStr == true;

  final isAdminStr = claims['x-hasura-is-admin'];
  final isAdmin = isAdminStr == 'true' || isAdminStr == true;

  // Also check allowed roles as a fallback
  final allowedRoles =
      (claims['x-hasura-allowed-roles'] as List?)?.cast<String>() ?? [];
  final isAdminFromRoles = allowedRoles.contains('admin');
  final emergencyContactOnlyClaim =
      claims['x-hasura-emergency-contact-only'];
  final isEmergencyContactOnly = emergencyContactOnlyClaim == 'true' ||
      emergencyContactOnlyClaim == true ||
      allowedRoles.contains('emergency_contact_only');

  debugPrint(
      "User roles: $allowedRoles, isAdmin: ${isAdmin || isAdminFromRoles}, isMod: $isMod, emergencyContactOnly: $isEmergencyContactOnly",);

  final exp = jwt['exp'] as int;

  final streamUserToken =
      jwt["https://mylifemyvoice.org.nz/stream_user_token"] as String;

  final auth = UserAuth(
    token: token,
    user_id: authId,
    stream_user_token: streamUserToken,
    expiry: DateTime.fromMillisecondsSinceEpoch(exp * 1000),
    is_mod: isMod,
    is_admin: isAdmin || isAdminFromRoles,
    is_emergency_contact_only: isEmergencyContactOnly,
  );

  // debugPrint("AUTH EXP: ${auth.expiry}");

  return auth;
}

Future<String?> authenticate(Uri url) async {
  try {
    return await FlutterWebAuth2.authenticate(
      url: url.toString(),
      callbackUrlScheme: callbackScheme,
    );
  } on PlatformException catch (e, s) {
    Sentry.captureException(e, stackTrace: s);
    debugPrint("Error authenticating: $e");
    return null;
  }
}
