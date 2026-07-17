import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:peer_support_mlmv/model/auth.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:http/http.dart' as http;

final deleteUserUrl = Uri.parse("$ACCOUNT_MGMT_API_ORIGIN/deleteUser");

class AccountApi {
  static Future<void> deleteUser(UserAuth userAuth) async {
    final response =
        await http.get(deleteUserUrl, headers: userAuth.authHeaders);

    if (response.statusCode != 200) {
      throw Exception("Failed to delete user:  ${response.toString()}");
    }
  }

  /// Returns the Hasura user id when [email] matches a registered Auth0 user.
  static Future<String?> lookupUserIdByEmail({
    required UserAuth userAuth,
    required String email,
  }) async {
    final normalizedEmail = email.replaceAll(RegExp(r'\s+'), '').toLowerCase();
    if (normalizedEmail.isEmpty) {
      debugPrint('[LiveChatInvite] Email lookup skipped: empty email');
      return null;
    }

    if (ACCOUNT_MGMT_API_ORIGIN.isEmpty) {
      debugPrint(
        '[LiveChatInvite] Email lookup for $normalizedEmail → SKIPPED '
        '(ACCOUNT_MGMT_API_ORIGIN not configured)',
      );
      return null;
    }

    final url = Uri.parse('$ACCOUNT_MGMT_API_ORIGIN/lookupUserByEmail');
    try {
      debugPrint('[LiveChatInvite] Email lookup checking: $normalizedEmail');
      final response = await http.post(
        url,
        headers: {
          ...userAuth.authHeaders,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'email': normalizedEmail}),
      );

      if (response.statusCode != 200) {
        debugPrint(
          '[LiveChatInvite] Email lookup for $normalizedEmail → FAILED '
          '(HTTP ${response.statusCode})',
        );
        return null;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final exists = data['exists'] == true;
      final userId = data['userId'];

      if (exists && userId is String) {
        debugPrint(
          '[LiveChatInvite] Email lookup for $normalizedEmail → EXISTS '
          '(app userId: $userId, will send in-app push)',
        );
        return userId;
      }

      debugPrint(
        '[LiveChatInvite] Email lookup for $normalizedEmail → NOT FOUND '
        '(no app account; invite link will be sent via SMS/email)',
      );
      return null;
    } catch (e, stack) {
      debugPrint(
        '[LiveChatInvite] Email lookup for $normalizedEmail → ERROR: $e',
      );
      debugPrint('$stack');
      return null;
    }
  }
}
