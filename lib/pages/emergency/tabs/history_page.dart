import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_history_log_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_log_empty_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/live_incident_view.dart';

class HistoryPage extends HookConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEmergencyLive = ref.watch(
      emergencyPlanStateProvider.select((state) => state.isEmergencyLive),
    );
    final historyEntries = ref.watch(
      emergencyPlanStateProvider.select((state) => state.historyEntries),
    );
    final bool hasHistory = historyEntries.isNotEmpty;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: isEmergencyLive
            ? const LiveIncidentView()
            : hasHistory
                ? const IncidentHistoryLogView()
                : const IncidentLogEmptyView(),
      ),
    );
  }
}
