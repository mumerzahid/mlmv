import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class CommunicationSection extends HookConsumerWidget {
  const CommunicationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    final bestCommunicationController = useUpdatingTextEditingController(emergencyPlan.bestCommunication);
    final responderNotesController = useUpdatingTextEditingController(emergencyPlan.responderNotes);
    final backupCommunicationController = useUpdatingTextEditingController(emergencyPlan.backupCommunication);


    return InfoCard(
      title: context.l10n.emergency_plan_communication_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_best_communication_label,
          hint: context.l10n.emergency_plan_best_communication_hint,
          controller: bestCommunicationController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(bestCommunication: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_responder_notes_label,
          hint: context.l10n.emergency_plan_responder_notes_hint,
          controller: responderNotesController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(responderNotes: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_backup_communication_label,
          hint: context.l10n.emergency_plan_backup_communication_hint,
          controller: backupCommunicationController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(backupCommunication: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
