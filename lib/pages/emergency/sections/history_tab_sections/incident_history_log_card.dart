import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';

class IncidentHistoryLogCard extends StatelessWidget {
  final bool isMarkedSafe;

  const IncidentHistoryLogCard({super.key, required this.isMarkedSafe});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMarkedSafe
              ? Color(0xff8CD0FD).withValues(alpha: 0.2)
              : Color(0xffE63946).withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isMarkedSafe
                ? context.l10n.emergency_incident_resolved_safe
                : context.l10n.emergency_incident_declared(
                    IncidentSelector.getLocalizedIncidentType(
                        context, "House Fire",),),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isMarkedSafe ? Color(0xff8CD0FD) : Colors.red,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            "16/03/2026, 2:54:51 pm",
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Color(0xffA0AEC0),
                ),
          ),
          // show actual date and time in this format
        ],
      ),
    );
  }
}
