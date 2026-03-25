import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_log_empty_view.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child:
            IncidentLogEmptyView(), // Emergency live ? LiveIncidentView() : if some history is there then IncidentHistoryLogView()
      ),
    );
  }
}
