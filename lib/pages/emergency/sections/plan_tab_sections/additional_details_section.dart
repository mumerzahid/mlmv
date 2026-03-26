import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

import 'package:peer_support_mlmv/util/UpdatingTextEditingControllerHook.dart';

class AdditionalDetailsSection extends HookConsumerWidget {
  const AdditionalDetailsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final emergencyPlan = uiState.plan;
    
    final powerDependencyController = useUpdatingTextEditingController(emergencyPlan.powerDependency);
    final homeEntryController = useUpdatingTextEditingController(emergencyPlan.homeEntry);
    final sensorySensitivitiesController = useUpdatingTextEditingController(emergencyPlan.sensorySensitivities);
    final preferredLanguageController = useUpdatingTextEditingController(emergencyPlan.preferredLanguage);
    final emergencyContactsAccessController = useUpdatingTextEditingController(emergencyPlan.emergencyContactsAccess);


    return InfoCard(
      title: context.l10n.emergency_plan_additional_details_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_power_dependency_label,
          hint: context.l10n.emergency_plan_power_dependency_hint,
          controller: powerDependencyController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(powerDependency: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_home_entry_label,
          hint: context.l10n.emergency_plan_home_entry_hint,
          controller: homeEntryController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(homeEntry: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_sensory_sensitivities_label,
          hint: context.l10n.emergency_plan_sensory_sensitivities_hint,
          controller: sensorySensitivitiesController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(sensorySensitivities: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_preferred_language_label,
          hint: context.l10n.emergency_plan_preferred_language_hint,
          controller: preferredLanguageController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(preferredLanguage: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_emergency_contacts_access_label,
          hint: context.l10n.emergency_plan_emergency_contacts_access_hint,
          controller: emergencyContactsAccessController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(emergencyContactsAccess: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}