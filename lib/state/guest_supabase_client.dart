import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Anon-only Supabase client for guest live chat (no Auth0 token).
final guestSupabaseClientProvider = Provider<SupabaseClient>((ref) {
  return SupabaseClient(SUPABASE_URL, SUPABASE_ANON_KEY);
});
