import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';

class IncidentUpdateCard extends HookConsumerWidget {
  const IncidentUpdateCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentType = ref.watch(
      emergencyPlanStateProvider.select((state) => state.selectedIncident),
    );

    final notifier = ref.read(emergencyPlanStateProvider.notifier);
    final isSubmitting = useState(false);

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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      context, incidentType.isEmpty ? "Unknown" : incidentType,),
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
                onPressed: () {
                  context.push('/emergency/declare');
                },
              ),
              const SizedBox(width: 8),
              CommonElevatedButton(
                verticalPadding: 8,
                label: context.l10n.emergency_i_am_safe_button,
                backgroundColor: AppTheme.emergencyPlanColor,
                foregroundColor: Colors.black,
                borderRadius: 12,
                isLoading: isSubmitting.value,
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Are you safe?"),
                      content: const Text("This will end the emergency session and expire the live tracking link for your contacts."),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text("NO, STAY ACTIVE"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text("YES, I AM SAFE"),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    isSubmitting.value = true;
                    await notifier.markEmergencySafe();
                    if (context.mounted) {
                      isSubmitting.value = false;
                    }
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
