import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/api/account.dart';
import 'package:peer_support_mlmv/model/auth.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:peer_support_mlmv/model/user.dart';

final UserAuthNotifierProvider =
    AsyncNotifierProvider<UserAuthNotifier, UserAuth?>(UserAuthNotifier.new);

class UserAuthNotifier extends AsyncNotifier<UserAuth?> {
  late final SharedPreferences prefs;
  static const TOKEN_KEY = 'tokenPrefKey';

  /// Prevents stacked Auth0 browser sessions (e.g. when opening /chats).
  bool _silentLoginInProgress = false;
  DateTime? _lastSilentLoginAttempt;
  static const _silentLoginCooldown = Duration(seconds: 30);

  @override
  FutureOr<UserAuth?> build() async {
    // SharedPreferences.
    prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(TOKEN_KEY);

    if (token != null) {
      try {
        final userAuth = userAuthFromToken(token);
        return _validateUserAuth(userAuth);

        //do logout on exception, can be caused by new builds changing the token format
      } on Exception {
        logout();
        debugPrint("Exception in UserAuthNotifier.build, logging out");
        rethrow;
      }
    }

    return null;
  }

  Future<UserAuth?> _validateUserAuth(UserAuth userAuth) async {
    if (userAuth.isValid()) {
      return userAuth;
    } else {
      final silentLogin = await attemptSilentLogin();

      if (silentLogin != null) {
        return silentLogin;
      }
    }

    invalidate_auth();
    return null;
  }

  Future<UserAuth?> readOrInvalidateIfExpired() async {
    final userAuth = await future;

    if (userAuth == null) {
      return null;
    }

    if (userAuth.isValid()) {
      return userAuth;
    }

    return _validateUserAuth(userAuth);
  }

  Future<void> signup() {
    return login(
      params: {
        'screen_hint': 'signup',
      },
    );
  }

  Future<UserAuth?> attemptSilentLogin() async {
    if (_silentLoginInProgress) {
      debugPrint('Silent login already in progress, skipping duplicate request');
      return state.valueOrNull;
    }

    final lastAttempt = _lastSilentLoginAttempt;
    if (lastAttempt != null &&
        DateTime.now().difference(lastAttempt) < _silentLoginCooldown) {
      debugPrint('Silent login cooldown active, skipping Auth0 web view');
      return state.valueOrNull;
    }

    _silentLoginInProgress = true;
    _lastSilentLoginAttempt = DateTime.now();
    try {
      final response = await login(params: {"prompt": "none"});

      if (response == null) {
        await prefs.remove(TOKEN_KEY);
      }

      return response;
    } finally {
      _silentLoginInProgress = false;
    }
  }

  Future<UserAuth?> login({Map<String, String> params = const {}}) async {
    final response = await authenticate(makeAuthUrl(params));

    if (response == null) {
      return null;
    }

    final token = Uri.parse(response.replaceAll("#", "?"))
        .queryParameters['access_token'];

    if (token == null) return null;

    final userAuth = userAuthFromToken(token);

    await prefs.setString(TOKEN_KEY, token);
    state = AsyncData(userAuth);

    return userAuth;
  }

  ///Deletes the user from the server and invalidates the auth token
  Future<void> delete() async {
    final userAuth = await readOrInvalidateIfExpired();

    if (userAuth == null) {
      return;
    }

    final userId = userAuth.user_id;

    debugPrint("Deleting user $userId");

    await AccountApi.deleteUser(userAuth);

    await logout();
  }

  Future<void> invalidate_auth() async {
    await prefs.remove(TOKEN_KEY);
    state = const AsyncData(null);
  }

  Future<void> logout() async {
    await authenticate(makeLogoutUrl());
    invalidate_auth();
  }
}

final currentUserInfoNetworkProvider = FutureProvider<User?>((ref) async {
  // final current_user_id = ref.watch(currentUserIdProvider);
  final authId = await ref
      .watch(UserAuthNotifierProvider.selectAsync((data) => data?.user_id));

  if (authId == null) {
    return null;
  } else {
    return ref.watch(publicUserProvider(authId).future);
  }
});

final currentUserIdProvider = FutureProvider<UserId?>((ref) async {
  return ref.watch(
    UserAuthNotifierProvider.selectAsync(
      (data) => data?.user_id.call((uuid) => uuid),
    ),
  );
});

final currentUserIsAdminProvider = FutureProvider<bool>((ref) async {
  final userAuth = await ref.watch(UserAuthNotifierProvider.future);
  return userAuth?.is_admin ?? false;
});

final currentUserIsModProvider = FutureProvider<bool>((ref) async {
  final isMod = await ref.watch(
    UserAuthNotifierProvider.selectAsync((data) => data?.is_mod),
  );
  return isMod ?? false;
});

// LEGACY (login invite flow): JWT role for restricted nav — guest chat replaced this.
// final currentUserIsEmergencyContactOnlyProvider = FutureProvider<bool>(...);
