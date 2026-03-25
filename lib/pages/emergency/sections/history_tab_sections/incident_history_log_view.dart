import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_history_log_card.dart';

class IncidentHistoryLogView extends StatelessWidget {
  const IncidentHistoryLogView({super.key});

  @override
  Widget build(BuildContext context) {
    // Show list of all history items
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Incident History Log",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        IncidentHistoryLogCard(isMarkedSafe: true),
        const SizedBox(height: 16),
        IncidentHistoryLogCard(isMarkedSafe: false),
      ],
    );
  }
}
