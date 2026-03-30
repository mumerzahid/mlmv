import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';

class IncidentUpdateCard extends StatelessWidget {
  const IncidentUpdateCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              Text(
                context.l10n.emergency_incident_status_incident,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.red,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                  IncidentSelector.getLocalizedIncidentType(
                      context, "House Fire",),
                  style: Theme.of(context).textTheme.bodyMedium,),
            ],
          ),
          Row(
            children: [
              CommonElevatedButton(
                verticalPadding: 8,
                label: context.l10n.emergency_incident_update_button,
                backgroundColor: Color(0xff003366),
                foregroundColor: Colors.white,
                borderRadius: 12,
                onPressed: () {},
              ),
              const SizedBox(width: 8),
              CommonElevatedButton(
                verticalPadding: 8,
                label: context.l10n.emergency_i_am_safe_button,
                backgroundColor: AppTheme.emergencyPlanColor,
                foregroundColor: Colors.black,
                borderRadius: 12,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
