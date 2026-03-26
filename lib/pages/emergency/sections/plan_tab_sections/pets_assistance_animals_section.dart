import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class PetsAssistanceAnimalsSection extends HookConsumerWidget {
  const PetsAssistanceAnimalsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    
    final petsInfoController = useUpdatingTextEditingController(emergencyPlan.petsInfo);
    final petSuppliesController = useUpdatingTextEditingController(emergencyPlan.petSupplies);
    final petCareProviderController = useUpdatingTextEditingController(emergencyPlan.petCareProvider);
    final petTransportController = useUpdatingTextEditingController(emergencyPlan.petTransport);


    return InfoCard(
      title: context.l10n.emergency_plan_pets_assistance_animals_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_pets_info_label,
          hint: context.l10n.emergency_plan_pets_info_hint,
          controller: petsInfoController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(petsInfo: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_pet_supplies_label,
          hint: context.l10n.emergency_plan_pet_supplies_hint,
          controller: petSuppliesController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(petSupplies: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_pet_care_provider_label,
          hint: context.l10n.emergency_plan_pet_care_provider_hint,
          controller: petCareProviderController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(petCareProvider: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_pet_transport_label,
          hint: context.l10n.emergency_plan_pet_transport_hint,
          controller: petTransportController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(petTransport: val)),
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
