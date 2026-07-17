import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_contact.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/add_update_field.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/broadcast_initiated_card.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/emergency_live_chat_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_history_log_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_update_card.dart';

class LiveIncidentView extends ConsumerWidget {
  const LiveIncidentView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionId = ref.watch(
      emergencyPlanStateProvider.select((s) => s.activeEmergencySessionId),
    );
    final enableLiveChat = ref.watch(
      emergencyPlanStateProvider.select((s) => s.enableLiveChat),
    );
    final planContacts = ref.watch(
      emergencyPlanStateProvider.select(
        (s) => s.activeEmergencySessionId == sessionId &&
                s.liveChatIncludePlanContacts
            ? s.plan.contacts
            : const <EmergencyContact>[],
      ),
    );
    final temporaryContacts = ref.watch(
      emergencyPlanStateProvider.select(
        (s) => s.activeEmergencySessionId == sessionId &&
                s.liveChatIncludeTemporaryContacts
            ? s.temporaryContacts
            : const <EmergencyContact>[],
      ),
    );
    final hasLiveChat = enableLiveChat &&
        ref.watch(
          emergencyPlanStateProvider.select(
            (s) => s.liveChatIncludePlanContacts || s.liveChatIncludeTemporaryContacts,
          ),
        );

    return Column(
      children: [
        IncidentUpdateCard(),
        const SizedBox(height: 40),
        BroadcastInitiatedCard(),
        const SizedBox(height: 20),
        if (sessionId != null && hasLiveChat) ...[
          EmergencyLiveChatSection(
            sessionId: sessionId,
            showLocationButton: true,
            planContacts: planContacts,
            temporaryContacts: temporaryContacts,
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 20),
        ],
        AddUpdateField(),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 20),
        IncidentHistoryLogView(),
      ],
    );
  }
}
