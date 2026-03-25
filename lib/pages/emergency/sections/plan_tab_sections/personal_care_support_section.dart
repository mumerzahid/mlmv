import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/widgets/common_text_field.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

class PersonalCareSupportSection extends HookConsumerWidget {
  const PersonalCareSupportSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialPlan = ref.read(emergencyPlanStateProvider);
    
    final dailyActivitiesController = useTextEditingController(text: initialPlan.dailyActivities);
    final criticalSupportsController = useTextEditingController(text: initialPlan.criticalSupports);
    final supportProviderController = useTextEditingController(text: initialPlan.supportProvider);
    final backupSupportPlanController = useTextEditingController(text: initialPlan.backupSupportPlan);

    return InfoCard(
      title: context.l10n.emergency_plan_personal_care_support_title,
      children: [
        CommonTextField(
          label: context.l10n.emergency_plan_daily_activities_label,
          hint: context.l10n.emergency_plan_daily_activities_hint,
          controller: dailyActivitiesController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(dailyActivities: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_critical_supports_label,
          hint: context.l10n.emergency_plan_critical_supports_hint,
          controller: criticalSupportsController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(criticalSupports: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_support_provider_label,
          hint: context.l10n.emergency_plan_support_provider_hint,
          controller: supportProviderController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(supportProvider: val)),
          textInputAction: TextInputAction.next,
        ),
        CommonTextField(
          label: context.l10n.emergency_plan_backup_support_plan_label,
          hint: context.l10n.emergency_plan_backup_support_plan_hint,
          controller: backupSupportPlanController,
          onChanged: (val) => ref.read(emergencyPlanStateProvider.notifier).updateField((p) => p.copyWith(backupSupportPlan: val)),
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
