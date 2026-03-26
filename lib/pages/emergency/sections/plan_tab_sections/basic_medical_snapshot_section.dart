import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class BasicMedicalSnapshotSection extends HookConsumerWidget {
  const BasicMedicalSnapshotSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    
    final healthNeedsController = useUpdatingTextEditingController(emergencyPlan.healthNeeds);
    final medicationSupplyController = useUpdatingTextEditingController(emergencyPlan.medicationSupply);
    final requireRefrigerationController = useUpdatingTextEditingController(emergencyPlan.requireRefrigeration);
    final criticalToSurvivalController = useUpdatingTextEditingController(emergencyPlan.criticalToSurvival);
    final howLongWithoutMedsController = useUpdatingTextEditingController(emergencyPlan.howLongWithoutMeds);


    return InfoCard(
      title: context.l10n.emergency_plan_basic_medical_snapshot_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_health_needs_label,
          hint: context.l10n.emergency_plan_health_needs_hint,
          controller: healthNeedsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(healthNeeds: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_medication_supply_label,
          hint: context.l10n.emergency_plan_medication_supply_hint,
          controller: medicationSupplyController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(medicationSupply: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_require_refrigeration_label,
          hint: context.l10n.emergency_plan_require_refrigeration_hint,
          controller: requireRefrigerationController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(requireRefrigeration: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_critical_survival_label,
          hint: context.l10n.emergency_plan_critical_survival_hint,
          controller: criticalToSurvivalController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(criticalToSurvival: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_how_long_without_meds_label,
          hint: context.l10n.emergency_plan_how_long_without_meds_hint,
          controller: howLongWithoutMedsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(howLongWithoutMeds: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
