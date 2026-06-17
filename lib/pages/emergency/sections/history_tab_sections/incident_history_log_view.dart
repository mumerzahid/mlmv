import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/incident_history_log_card.dart';

class IncidentHistoryLogView extends HookConsumerWidget {
  const IncidentHistoryLogView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyEntries = ref.watch(
      emergencyPlanStateProvider.select((state) => state.historyEntries),
    ).where(
      (entry) =>
          !(entry.updateMessage?.startsWith('Initial Location:') ?? false),
    ).toList();
    // Show list of all history items
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (historyEntries.isNotEmpty) ...[
          Text(
            "Incident History Log",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ...historyEntries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: IncidentHistoryLogCard(entry: entry),
              ),),
        ],
      ],
    );
  }
}
