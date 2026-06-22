import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/pages/emergency/info_select_field.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class PrimaryInfoSection extends HookConsumerWidget {
  const PrimaryInfoSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    final fullNameController = useUpdatingTextEditingController(emergencyPlan.fullName);
    final preferredNameController = useUpdatingTextEditingController(emergencyPlan.preferredName);
    final regionController = useUpdatingTextEditingController(emergencyPlan.region);

    return InfoCard(
      title: context.l10n.emergency_plan_primary_info_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_full_name_label,
          hint: context.l10n.emergency_plan_full_name_hint,
          controller: fullNameController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(fullName: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_preferred_name_label,
          hint: context.l10n.emergency_plan_preferred_name_hint,
          controller: preferredNameController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(preferredName: val)),
          textInputAction: TextInputAction.next,
        ),
        InfoSelectField(
          label: context.l10n.emergency_plan_region_label,
          hint: context.l10n.emergency_plan_region_hint,
          options: Region.values.map((r) => r.getLabel(context.l10n)).toList(),
          controller: regionController,
          onChanged: (String val) {
            regionController.text = val;
            ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(region: val));
          },
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
