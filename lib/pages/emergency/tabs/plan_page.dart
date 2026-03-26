import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/additional_details_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/basic_medical_snapshot_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/communication_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/confirm_and_sync_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/emergency_contacts_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/evacuation_planning_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/food_water_supplies_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/living_situation_utilities_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/personal_care_support_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/pets_assistance_animals_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/power_equipment_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/primary_info_section.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/plan_tab_sections/support_accessibility_section.dart';
import 'package:peer_support_mlmv/util/theme.dart';

import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class PlanPage extends HookConsumerWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(emergencyPlanStateProvider);
    final syncStatus = uiState.syncStatus;

    if (uiState.isInitialLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }



    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                context.l10n.my_plan,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.emergencyPlanColor,
                ),
              ),
              const SizedBox(width: 8),
              if (syncStatus == SyncStatus.syncing)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (syncStatus == SyncStatus.success)
                const Icon(Icons.check_circle, color: Colors.green, size: 16)
              else if (syncStatus == SyncStatus.error)
                const Icon(Icons.error, color: Colors.red, size: 16),
              const Spacer(),
              Text(context.l10n.sync_offline_guidance),
            ],
          ),
          const SizedBox(height: 16),


          /// Primary Info
          const PrimaryInfoSection(),
          const SizedBox(height: 16),

          /// Support & Accessibility
          const SupportAccessibilitySection(),
          const SizedBox(height: 16),

          /// Additional Details
          const AdditionalDetailsSection(),
          const SizedBox(height: 16),

          /// Basic & Medical Snapshot
          const BasicMedicalSnapshotSection(),
          const SizedBox(height: 16),

          /// Power & Equipment
          const PowerEquipmentSection(),
          const SizedBox(height: 16),

          /// Personal Care & Support
          const PersonalCareSupportSection(),
          const SizedBox(height: 16),

          /// Communication
          const CommunicationSection(),
          const SizedBox(height: 16),

          /// Living Situation & Utilities
          const LivingSituationUtilitiesSection(),
          const SizedBox(height: 16),

          /// Food, Water & Supplies
          const FoodWaterSuppliesSection(),
          const SizedBox(height: 16),

          /// Evacuation Planning
          const EvacuationPlanningSection(),
          const SizedBox(height: 16),

          /// Pets & Assistance Animals
          const PetsAssistanceAnimalsSection(),
          const SizedBox(height: 16),

          /// Emergency Contacts
          const EmergencyContactsSection(),
          const SizedBox(height: 16),

          /// Confirm Button
          const ConfirmAndSyncSection(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
