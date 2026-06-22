import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_history_log_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_log_empty_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/live_incident_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/supporter_live_emergency_view.dart';

class HistoryPage extends HookConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final supporterSessionAsync = ref.watch(supporterLiveEmergencySessionProvider);

    if (uiState.isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isEmergencyLive = uiState.isEmergencyLive;
    final historyEntries = uiState.historyEntries;
    final bool hasHistory = historyEntries.isNotEmpty;
    final supporterSessionId = supporterSessionAsync.valueOrNull;

    Widget content;
    if (isEmergencyLive) {
      content = const LiveIncidentView();
    } else if (supporterSessionId != null) {
      content = SupporterLiveEmergencyView(sessionId: supporterSessionId);
    } else if (hasHistory) {
      content = const IncidentHistoryLogView();
    } else {
      content = const IncidentLogEmptyView();
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: content,
      ),
    );
  }
}
