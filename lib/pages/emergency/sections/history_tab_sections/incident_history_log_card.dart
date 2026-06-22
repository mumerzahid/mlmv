import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/model/history_log_entry.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/history_tab_sections/emergency_image_renderer.dart';

class IncidentHistoryLogCard extends StatelessWidget {
  final HistoryLogEntry entry;

  const IncidentHistoryLogCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: entry.isMarkedSafe
              ? const Color(0xff8CD0FD).withValues(alpha: 0.2)
              : const Color(0xffE63946).withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.updateMessage != null || entry.updateImage != null)
            Text(
              "Update: ${entry.updateMessage ?? 'Attached Photo'}",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.red,
                  ),
            )
          else
            Text(
              entry.isMarkedSafe
                  ? context.l10n.emergency_incident_resolved_safe
                  : context.l10n.emergency_incident_declared(
                      IncidentSelector.getLocalizedIncidentType(
                        context,
                        entry.type,
                      ),
                    ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: entry.isMarkedSafe ? const Color(0xff8CD0FD) : Colors.red,
                  ),
            ),
          if (entry.updateImage != null) ...[
            const SizedBox(height: 12),
            Container(
              height: 100,
              width: 100,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade300,
              ),
              child: EmergencyImageRenderer(mediaItem: entry.updateImage!),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            DateFormat('dd/MM/yyyy, h:mm:ss a').format(entry.timestamp),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: const Color(0xffA0AEC0),
                ),
          ),
          // show actual date and time in this format
        ],
      ),
    );
  }
}
