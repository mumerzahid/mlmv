import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class SupportAccessibilitySection extends HookConsumerWidget {
  const SupportAccessibilitySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    final communicationNeedsController =
        useUpdatingTextEditingController(emergencyPlan.communicationNeeds);

    final mobilityNeedsController =
        useUpdatingTextEditingController(emergencyPlan.mobilityNeeds);
    final medicalConditionsController =
        useUpdatingTextEditingController(emergencyPlan.medicalConditions);
    final medicationsController =
        useUpdatingTextEditingController(emergencyPlan.medications);


    return InfoCard(
      title: context.l10n.emergency_plan_support_accessibility_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_communication_needs_label,
          hint: context.l10n.emergency_plan_communication_needs_hint,
          controller: communicationNeedsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(communicationNeeds: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_mobility_needs_label,
          hint: context.l10n.emergency_plan_mobility_needs_hint,
          controller: mobilityNeedsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(mobilityNeeds: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_medical_conditions_label,
          hint: context.l10n.emergency_plan_medical_conditions_hint,
          controller: medicalConditionsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(medicalConditions: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_medications_label,
          hint: context.l10n.emergency_plan_medications_hint,
          controller: medicationsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(medications: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
