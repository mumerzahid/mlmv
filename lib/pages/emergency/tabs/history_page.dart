import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_dashboard_provider.dart';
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
    final supporterSessionAsync =
        ref.watch(supporterLiveEmergencySessionProvider);
    final supporterChatSessionAsync =
        ref.watch(supporterEmergencyChatSessionProvider);

    if (uiState.isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isEmergencyLive = uiState.isEmergencyLive;
    final historyEntries = uiState.historyEntries;
    final bool hasHistory = historyEntries.isNotEmpty;
    final joinedSessionId = ref.watch(joinedEmergencyChatSessionProvider);
    final supporterSessionId = joinedSessionId ??
        supporterSessionAsync.valueOrNull ??
        supporterChatSessionAsync.valueOrNull;
    final isSupporterLiveChat =
        supporterSessionAsync.valueOrNull != null || joinedSessionId != null;

    Widget content;
    if (isEmergencyLive) {
      content = const LiveIncidentView();
    } else if (supporterSessionId != null) {
      content = SupporterLiveEmergencyView(
        sessionId: supporterSessionId,
        readOnly: !isSupporterLiveChat,
      );
    } else if (hasHistory) {
      content = const IncidentHistoryLogView();
    } else {
      content = const IncidentLogEmptyView();
    }

    return SingleChildScrollView(
      key: ValueKey(
        'history-${isEmergencyLive ? 'live' : 'idle'}-'
        '${supporterSessionId ?? 'none'}',
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: content,
      ),
    );
  }
}
