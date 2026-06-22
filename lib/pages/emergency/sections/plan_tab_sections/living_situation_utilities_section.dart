import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class LivingSituationUtilitiesSection extends HookConsumerWidget {
  const LivingSituationUtilitiesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    final homeExitsController = useUpdatingTextEditingController(emergencyPlan.homeExits);
    final utilityShutoffsController = useUpdatingTextEditingController(emergencyPlan.utilityShutoffs);
    final emergencyGrabBagController = useUpdatingTextEditingController(emergencyPlan.emergencyGrabBag);


    return InfoCard(
      title: context.l10n.emergency_plan_living_situation_utilities_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_home_exits_label,
          hint: context.l10n.emergency_plan_home_exits_hint,
          controller: homeExitsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(homeExits: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_utility_shutoffs_label,
          hint: context.l10n.emergency_plan_utility_shutoffs_hint,
          controller: utilityShutoffsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(utilityShutoffs: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_emergency_grab_bag_label,
          hint: context.l10n.emergency_plan_emergency_grab_bag_hint,
          controller: emergencyGrabBagController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(emergencyGrabBag: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
