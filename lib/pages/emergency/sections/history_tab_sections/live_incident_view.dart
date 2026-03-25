import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/add_update_field.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/broadcast_initiated_card.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_history_log_view.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_update_card.dart';

class LiveIncidentView extends StatelessWidget {
  const LiveIncidentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IncidentUpdateCard(),
        const SizedBox(height: 40),
        BroadcastInitiatedCard(),
        const SizedBox(height: 20),
        AddUpdateField(),
        const SizedBox(height: 20),
        Divider(),
        const SizedBox(height: 20),
        IncidentHistoryLogView(),

      ],
    );
  }
}
