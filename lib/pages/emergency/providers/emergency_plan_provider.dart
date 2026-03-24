import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';

class EmergencyPlanState extends Notifier<EmergencyPlan> {
  @override
  EmergencyPlan build() {
    return const EmergencyPlan();
  }

  void updateField(EmergencyPlan Function(EmergencyPlan) update) {
    state = update(state);
  }

  void selectIncident({required String incident}) {
    state = state.copyWith(
      selectedIncident: state.selectedIncident == incident ? '' : incident,
    );
  }

  void addContact(EmergencyContact contact) {
    state = state.copyWith(
      contacts: [...state.contacts, contact],
    );
  }

  void removeContact(EmergencyContact contact) {
    state = state.copyWith(
      contacts: state.contacts.where((c) => c != contact).toList(),
    );
  }
}

final emergencyPlanStateProvider = NotifierProvider<EmergencyPlanState, EmergencyPlan>(() {
  return EmergencyPlanState();
});
