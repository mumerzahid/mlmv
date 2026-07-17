import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_dashboard_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/location_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/alert_message_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/declare_emergency_header.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/emergency_photos_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/gps_live_tracking_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/last_minute_recipient_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/live_chat_contact_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/declare_emergency/sms_or_email_selection_widget.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_live_chat_contacts.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_message_formatter.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/widgets/constrained_action_button.dart';

class DeclareEmergencyView extends HookConsumerWidget {
  const DeclareEmergencyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(emergencyPlanStateProvider.notifier);
    final isSms =
        ref.watch(emergencyPlanStateProvider.select((state) => state.sendSms));
    final isEmail = ref
        .watch(emergencyPlanStateProvider.select((state) => state.sendEmail));
    final whoAreYouWith = ref.watch(
      emergencyPlanStateProvider.select((state) => state.whoAreYouWith),
    );
    final currentSituation = ref.watch(
      emergencyPlanStateProvider.select((state) => state.currentSituation),
    );
    final whoWithController = useTextEditingController();
    final currentSituationController = useTextEditingController();
    final isSubmitting = useState(false);
    final locationNotifier = ref.read(locationTrackingProvider.notifier);

    useEffect(() {
      if (whoWithController.text != whoAreYouWith) {
        whoWithController.text = whoAreYouWith;
      }
      return null;
    }, [whoAreYouWith]);

    useEffect(() {
      if (currentSituationController.text != currentSituation) {
        currentSituationController.text = currentSituation;
      }
      return null;
    }, [currentSituation]);

    useEffect(() {
      // Trigger initial location fetch on view entry
      Future.microtask(() => locationNotifier.fetchInitialLocation());
      return null;
    }, []);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            const DeclareEmergencyHeader(),
            const Divider(),
            const SizedBox(height: 16),

            /// Alert Message Section
            const AlertMessageSection(),
            const SizedBox(height: 16),

            /// sms/email selection section
            Row(
              children: [
                Expanded(
                  child: SmsOrEmailSelectionWidget(
                    text: "SMS ALERT",
                    semanticLabel: "Send SMS alert to emergency contacts",
                    value: isSms,
                    onChanged: (val) => notifier.toggleSms(value: val ?? false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SmsOrEmailSelectionWidget(
                    text: "EMAIL ALERT",
                    semanticLabel: "Send Email alert to emergency contacts",
                    value: isEmail,
                    onChanged: (val) =>
                        notifier.toggleEmail(value: val ?? false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            /// Live chat contact selection
            const LiveChatContactSection(),
            const SizedBox(height: 16),

            /// Who are you with. it updates the STATUS field of alert message.
            CommonTextField(
              label: "Who are you with",
              hint: "e.g. My service dog, family members",
              controller: whoWithController,
              onChanged: (val) => notifier.updateWhoAreYouWith(value: val),
            ),

            const SizedBox(height: 16),

            /// Last minute recipient
            const LastMinuteRecipientSection(),
            const SizedBox(height: 16),

            ///  Current Situation. it updates the CONTEXT field of alert message.
            CommonTextField(
              label: "Current Situation",
              hint: "What is happening right now?",
              controller: currentSituationController,
              maxLines: 4,
              onChanged: (val) => notifier.updateCurrentSituation(value: val),
            ),
            const SizedBox(height: 16),

            /// Emergency Photos
            const EmergencyPhotosSection(),
            const SizedBox(height: 16),

            /// GPS Live Tracking
            const GpsLiveTrackingSection(),
            const SizedBox(height: 16),

            ConstrainedActionButton(
              child: CommonElevatedButton(
                label: "BROADCAST ALERT",
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                borderRadius: 12,
                verticalPadding: 16,
                isLoading: isSubmitting.value,
                onPressed: () async {
                  final state = ref.read(emergencyPlanStateProvider);
                  if (state.enableLiveChat && !hasLiveChatContactSelection(state)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Select plan contacts and/or temporary contacts for live chat, '
                          'or turn off the Live Chat option.',
                        ),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  isSubmitting.value = true;
                  
                  final incidentType = state.selectedIncident;
                  final type = incidentType.isEmpty ? "Unknown" : incidentType;

                  // Get the full formatted message as shown in the preview
                  final fullMessage = EmergencyMessageFormatter.formatFullMessage(
                    context, 
                    state.plan,
                    whoAreYouWith: state.whoAreYouWith,
                    currentSituation: state.currentSituation,
                    selectedIncident: state.selectedIncident,
                    currentLocationAddress: state.currentLocationAddress,
                    temporaryContacts: state.temporaryContacts,
                  );

                  final tracking = ref.read(locationTrackingProvider);
                  final location = tracking.lastPosition;
                  String? locationMessage;
                  if (location != null) {
                    locationMessage =
                        'Initial Location: https://www.google.com/maps?q=${location.latitude},${location.longitude}';
                  }

                  final success = state.isEmergencyLive
                      ? await notifier.broadcastLiveUpdate(
                          type: type,
                          fullMessage: fullMessage,
                          isTrackingEnabled: tracking.isTracking,
                          trackingDuration: tracking.selectedDuration,
                        )
                      : await notifier.startEmergency(
                          type: type,
                          fullMessage: fullMessage,
                          locationMessage: locationMessage,
                          isTrackingEnabled: tracking.isTracking,
                          trackingDuration: tracking.selectedDuration,
                        );

                  if (context.mounted) {
                    isSubmitting.value = false;
                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Failed to declare emergency. Run Supabase '
                            'migrations for emergency_sessions, then try again.',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    ref.read(emergencyTabIndexProvider.notifier).state = 2;
                    await ref
                        .read(emergencyPlanStateProvider.notifier)
                        .refreshLiveSessionForHistoryTab();
                    ref.invalidate(supporterLiveEmergencySessionProvider);
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/emergency');
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
