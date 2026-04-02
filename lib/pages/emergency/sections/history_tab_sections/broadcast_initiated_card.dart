import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';

class BroadcastInitiatedCard extends HookConsumerWidget {
  const BroadcastInitiatedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentType = ref.watch(
      emergencyPlanStateProvider.select((state) => state.plan.selectedIncident),
    );
    final contactCount = ref.watch(
      emergencyPlanStateProvider.select((state) => state.plan.contacts.length),
    );

    final localizedIncidentType = IncidentSelector.getLocalizedIncidentType(
      context,
      incidentType.isEmpty ? "Unknown" : incidentType,
    );
    return CommonCard(
      child: Text(
        "BROADCAST INITIATED: $localizedIncidentType. ALERTING $contactCount CONTACTS WITH FULL PLAN DETAILS.",
      ),
    );
  }
}
