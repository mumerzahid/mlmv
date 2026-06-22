import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class FoodWaterSuppliesSection extends HookConsumerWidget {
  const FoodWaterSuppliesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    final foodSupplyController = useUpdatingTextEditingController(emergencyPlan.foodSupply);
    final waterSupplyController = useUpdatingTextEditingController(emergencyPlan.waterSupply);
    final dietaryNeedsController = useUpdatingTextEditingController(emergencyPlan.dietaryNeeds);


    return InfoCard(
      title: context.l10n.emergency_plan_food_water_supplies_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_food_supply_label,
          hint: context.l10n.emergency_plan_food_supply_hint,
          controller: foodSupplyController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(foodSupply: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_water_supply_label,
          hint: context.l10n.emergency_plan_water_supply_hint,
          controller: waterSupplyController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(waterSupply: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_dietary_needs_label,
          hint: context.l10n.emergency_plan_dietary_needs_hint,
          controller: dietaryNeedsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(dietaryNeeds: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
