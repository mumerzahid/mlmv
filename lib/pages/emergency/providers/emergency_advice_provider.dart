import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_advice.dart';
// import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
// import 'package:peer_support_mlmv/services/gemini_service.dart';

// final geminiServiceProvider = Provider((ref) => GeminiService());

final emergencyAdviceProvider =
    AsyncNotifierProvider<EmergencyAdviceNotifier, EmergencyAdvice?>(
  EmergencyAdviceNotifier.new,
);

class EmergencyAdviceNotifier extends AsyncNotifier<EmergencyAdvice?> {
  @override
  Future<EmergencyAdvice?> build() async {
    // AI advice disabled while UI is hidden — re-enable with advice_section.dart
    return null;

    // final selectedIncident = ref.watch(
    //   emergencyPlanStateProvider.select((s) => s.selectedIncident),
    // );
    //
    // if (selectedIncident.isEmpty) return null;
    //
    // return _fetchAdvice(selectedIncident);
  }

  // Future<EmergencyAdvice> _fetchAdvice(String incidentType) async {
  //   final service = ref.read(geminiServiceProvider);
  //   return service.getEmergencyAdvice(incidentType);
  // }

  Future<void> refresh() async {
    // AI advice disabled while UI is hidden — re-enable with advice_section.dart
    return;

    // final selectedIncident = ref.read(
    //   emergencyPlanStateProvider.select((s) => s.selectedIncident),
    // );
    //
    // if (selectedIncident.isEmpty) return;
    //
    // state = const AsyncValue.loading();
    // state = await AsyncValue.guard(() => _fetchAdvice(selectedIncident));
  }
}
