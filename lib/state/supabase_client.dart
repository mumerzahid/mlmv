import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:peer_support_mlmv/util/env.dart';

final supabaseClientProvider = FutureProvider<SupabaseClient>((ref) async {
  final userAuth = await ref.watch(UserAuthNotifierProvider.future);
  final authNotifier = ref.read(UserAuthNotifierProvider.notifier);

  debugPrint('🔐 Supabase - Auth token present: ${userAuth?.token != null}');
  if (userAuth?.token != null) {
    debugPrint('🔐 Supabase - Token length: ${userAuth!.token.length}');
  }

  final client = SupabaseClient(
    SUPABASE_URL,
    SUPABASE_ANON_KEY,
    accessToken: () async {
      final auth = await authNotifier.readOrInvalidateIfExpired();
      return auth?.token;
    },
  );

  return client;
});
