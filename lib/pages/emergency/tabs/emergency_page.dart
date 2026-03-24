import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/advice_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';

class EmergencyPage extends HookWidget {
  const EmergencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.emergency_i_need_help,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            /// Incident Selection Section
            const IncidentSelector(),
            const SizedBox(height: 16),

            /// Advice Section
            const AdviceSection(),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
