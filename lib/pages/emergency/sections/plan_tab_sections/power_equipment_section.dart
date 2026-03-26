import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class PowerEquipmentSection extends HookConsumerWidget {
  const PowerEquipmentSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    
    final relyOnPowerEquipController = useUpdatingTextEditingController(emergencyPlan.relyOnPowerEquip);
    final hoursOfBackupPowerController = useUpdatingTextEditingController(emergencyPlan.hoursOfBackupPower);
    final powerRegisteredController = useUpdatingTextEditingController(emergencyPlan.powerRegistered);
    final assistiveEquipController = useUpdatingTextEditingController(emergencyPlan.assistiveEquip);
    final sparePartsController = useUpdatingTextEditingController(emergencyPlan.spareParts);


    return InfoCard(
      title: context.l10n.emergency_plan_power_equipment_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_rely_power_equip_label,
          hint: context.l10n.emergency_plan_rely_power_equip_hint,
          controller: relyOnPowerEquipController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(relyOnPowerEquip: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_hours_backup_power_label,
          hint: context.l10n.emergency_plan_hours_backup_power_hint,
          controller: hoursOfBackupPowerController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(hoursOfBackupPower: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_power_registered_label,
          hint: context.l10n.emergency_plan_power_registered_hint,
          controller: powerRegisteredController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(powerRegistered: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_assistive_equip_label,
          hint: context.l10n.emergency_plan_assistive_equip_hint,
          controller: assistiveEquipController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(assistiveEquip: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_spare_parts_label,
          hint: context.l10n.emergency_plan_spare_parts_hint,
          controller: sparePartsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(spareParts: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
