import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/pages/emergency/info_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

class FoodWaterSuppliesSection extends HookConsumerWidget {
  const FoodWaterSuppliesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialPlan = ref.read(emergencyPlanStateProvider);
    
    final foodSupplyController = useTextEditingController(text: initialPlan.foodSupply);
    final waterSupplyController = useTextEditingController(text: initialPlan.waterSupply);
    final dietaryNeedsController = useTextEditingController(text: initialPlan.dietaryNeeds);

    return InfoCard(
      title: context.l10n.emergency_plan_food_water_supplies_title,
      children: [
        InfoTextField(
          label: context.l10n.emergency_plan_food_supply_label,
          hint: context.l10n.emergency_plan_food_supply_hint,
          controller: foodSupplyController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(foodSupply: val)),
          textInputAction: TextInputAction.next,
        ),
        InfoTextField(
          label: context.l10n.emergency_plan_water_supply_label,
          hint: context.l10n.emergency_plan_water_supply_hint,
          controller: waterSupplyController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(waterSupply: val)),
          textInputAction: TextInputAction.next,
        ),
        InfoTextField(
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
