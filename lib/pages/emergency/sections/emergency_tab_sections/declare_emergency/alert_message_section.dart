import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/alert_message_footer.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_message_formatter.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';

class AlertMessageSection extends HookConsumerWidget {
  const AlertMessageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenHeight = MediaQuery.of(context).size.height;
    final uiState = ref.watch(emergencyPlanStateProvider);
    final plan = uiState.plan;
    final formattedMessage = EmergencyMessageFormatter.formatFullMessage(
      context, 
      plan,
      whoAreYouWith: uiState.whoAreYouWith,
      currentSituation: uiState.currentSituation,
      selectedIncident: uiState.selectedIncident,
      currentLocationAddress: uiState.currentLocationAddress,
      temporaryContacts: uiState.temporaryContacts,
    );
    return Column(
      children: [
        /// ALERT MESSAGE PREVIEW SECTION
        Text(
          "ALERT MESSAGE PREVIEW (FULL PLAN INCLUDED)",
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        /// The Message Container
        CommonCard(
          padding: EdgeInsets.zero, //handle inner padding
          child: SizedBox(
            height: screenHeight * 0.5,
            child: Column(
              children: [
                /// Message Content - Scrollable
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      formattedMessage,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: 'Courier', // to Give it a "message" feel
                        height: 1.5,
                      ),
                    ),
                  ),
                ),

                /// Footer indicator
                const AlertMessageFooter(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
