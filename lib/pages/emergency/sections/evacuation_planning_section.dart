import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/pages/emergency/info_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

class EvacuationPlanningSection extends HookConsumerWidget {
  const EvacuationPlanningSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialPlan = ref.read(emergencyPlanStateProvider);
    
    final evacuationTriggersController = useTextEditingController(text: initialPlan.evacuationTriggers);
    final evacuationHelperController = useTextEditingController(text: initialPlan.evacuationHelper);

    return InfoCard(
      title: context.l10n.emergency_plan_evacuation_planning_title,
      children: [
        InfoTextField(
          label: context.l10n.emergency_plan_evacuation_triggers_label,
          hint: context.l10n.emergency_plan_evacuation_triggers_hint,
          controller: evacuationTriggersController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(evacuationTriggers: val)),
          textInputAction: TextInputAction.next,
        ),
        InfoTextField(
          label: context.l10n.emergency_plan_evacuation_helper_label,
          hint: context.l10n.emergency_plan_evacuation_helper_hint,
          controller: evacuationHelperController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(evacuationHelper: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
