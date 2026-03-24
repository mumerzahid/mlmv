import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/pages/emergency/info_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

class CommunicationSection extends HookConsumerWidget {
  const CommunicationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialPlan = ref.read(emergencyPlanStateProvider);
    
    final bestCommunicationMethodController = useTextEditingController(text: initialPlan.bestCommunication);
    final responderCommunicationNotesController = useTextEditingController(text: initialPlan.responderNotes);
    final backupCommunicationMethodController = useTextEditingController(text: initialPlan.backupCommunication);

    return InfoCard(
      title: context.l10n.emergency_plan_communication_title,
      children: [
        InfoTextField(
          label: context.l10n.emergency_plan_best_communication_label,
          hint: context.l10n.emergency_plan_best_communication_hint,
          controller: bestCommunicationMethodController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(bestCommunication: val)),
          textInputAction: TextInputAction.next,
        ),
        InfoTextField(
          label: context.l10n.emergency_plan_responder_notes_label,
          hint: context.l10n.emergency_plan_responder_notes_hint,
          controller: responderCommunicationNotesController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(responderNotes: val)),
          textInputAction: TextInputAction.next,
        ),
        InfoTextField(
          label: context.l10n.emergency_plan_backup_communication_label,
          hint: context.l10n.emergency_plan_backup_communication_hint,
          controller: backupCommunicationMethodController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(backupCommunication: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
