import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:peer_support_mlmv/util/env.dart';

final supabaseClientProvider = FutureProvider<SupabaseClient>((ref) async {
  final userAuth = await ref.watch(UserAuthNotifierProvider.future);

  final authToken = userAuth?.token;

  debugPrint('🔐 Supabase - Auth token present: ${authToken != null}');
  if (authToken != null) {
    debugPrint('🔐 Supabase - Token length: ${authToken.length}');
  }

  return SupabaseClient(
    SUPABASE_URL,
    SUPABASE_ANON_KEY,
    accessToken: authToken != null ? () async => authToken : null,
  );
});
