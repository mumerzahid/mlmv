import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/routing/go_router.dart';
import 'package:peer_support_mlmv/util/router.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';

class AdviceSection extends ConsumerWidget {
  const AdviceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final selectedIncident = uiState.plan.selectedIncident;
    return selectedIncident.isNotEmpty
        ? CommonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.emergency_advice_title(selectedIncident),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.maxFinite,
                  child: CommonElevatedButton(
                    label: context.l10n.declare_emergency_now,
                    backgroundColor: uiState.isEmergencyLive ? Colors.grey : Colors.red,
                    foregroundColor: Colors.white,
                    borderRadius: 12,
                    onPressed: () {
                      if (uiState.isEmergencyLive) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                "An emergency is already live. Please resolve it or send an update from the History tab.",),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }
                      context.pushTyped(NamedRoute.declare_emergency);
                    },
                  ),
                ),
              ],
            ),
          )
        : Center(
          child: Text(
              context.l10n.select_type_above_to_see_advice,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        );
  }
}
