import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_plan_repository.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_plan_repository_impl.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';

final emergencyPlanRepositoryProvider = Provider<EmergencyPlanRepository>((ref) {
  
  final supabaseClientAsync = ref.watch(supabaseClientProvider);
  
  return supabaseClientAsync.maybeWhen(
    data: (client) => EmergencyPlanRepositoryImpl(supabaseClient: client),
    orElse: () => EmergencyPlanRepositoryImpl(supabaseClient: null),
  );

});
