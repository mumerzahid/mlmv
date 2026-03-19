import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/pages/emergency/contact_form.dart';
import 'package:peer_support_mlmv/pages/emergency/info_card.dart';
import 'package:peer_support_mlmv/pages/emergency/info_select_field.dart';
import 'package:peer_support_mlmv/pages/emergency/info_text_field.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';

class PlanPage extends HookWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fullNameController = useTextEditingController();
    final communicationNeedsController = useTextEditingController();
    final mobilityNeedsController = useTextEditingController();
    final medicalConditionsController = useTextEditingController();
    final medicationsController = useTextEditingController();
    final preferredNameController = useTextEditingController();
    final regionController = useTextEditingController();
    final powerDependencyController = useTextEditingController();
    final homeEntryController = useTextEditingController();
    final sensorySensitivitiesController = useTextEditingController();
    final preferredLanguageController = useTextEditingController();
    final emergencyContactsAccessController = useTextEditingController();
    final healthNeedsController = useTextEditingController();
    final medicationAndSupplyController = useTextEditingController();
    final requireRefrigerationController = useTextEditingController();
    final criticalToSurvivalController = useTextEditingController();
    final howLongWithoutMedicationController = useTextEditingController();
    final relyOnPowerEquipController = useTextEditingController();
    final hoursOfBackupPowerController = useTextEditingController();
    final powerDependencyRegisteredController = useTextEditingController();
    final assistiveEquipController = useTextEditingController();
    final sparePartController = useTextEditingController();
    final dailyActivitiesController = useTextEditingController();
    final criticalSupportsController = useTextEditingController();
    final supportProviderController = useTextEditingController();
    final backupSupportPlanController = useTextEditingController();
    final bestCommunicationMethodController = useTextEditingController();
    final responderCommunicationNotesController = useTextEditingController();
    final backupCommunicationMethodController = useTextEditingController();
    final homeExitsController = useTextEditingController();
    final utilityShutoffsController = useTextEditingController();
    final emergencyGrabBagController = useTextEditingController();
    final foodSupplyController = useTextEditingController();
    final waterSupplyController = useTextEditingController();
    final dietaryNeedsController = useTextEditingController();
    final evacuationTriggersController = useTextEditingController();
    final evacuationHelperController = useTextEditingController();
    final petsInfoController = useTextEditingController();
    final petSuppliesController = useTextEditingController();
    final petCareProviderController = useTextEditingController();
    final petTransportController = useTextEditingController();

    final isAddingContact = useState(false);
    final emergencyContacts = useState<List<Map<String, String>>>([]);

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
              const Spacer(),
              Text(context.l10n.sync_offline_guidance),
            ],
          ),
          const SizedBox(height: 16),

          /// Primary Info
          InfoCard(
            title: context.l10n.emergency_plan_primary_info_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_full_name_label,
                hint: context.l10n.emergency_plan_full_name_hint,
                controller: fullNameController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_preferred_name_label,
                hint: context.l10n.emergency_plan_preferred_name_hint,
                controller: preferredNameController,
                textInputAction: TextInputAction.next,
              ),
              InfoSelectField(
                label: context.l10n.emergency_plan_region_label,
                hint: context.l10n.emergency_plan_region_hint,
                options: Region.values.map((r) => r.getLabel(context.l10n)).toList(),
                onChanged: (String val) => regionController.text = val,
                controller: regionController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Support & Accessibility
          InfoCard(
            title: context.l10n.emergency_plan_support_accessibility_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_communication_needs_label,
                hint: context.l10n.emergency_plan_communication_needs_hint,
                controller: communicationNeedsController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_mobility_needs_label,
                hint: context.l10n.emergency_plan_mobility_needs_hint,
                controller: mobilityNeedsController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_medical_conditions_label,
                hint: context.l10n.emergency_plan_medical_conditions_hint,
                controller: medicalConditionsController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_medications_label,
                hint: context.l10n.emergency_plan_medications_hint,
                controller: medicationsController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Additional Details
          InfoCard(
            title: context.l10n.emergency_plan_additional_details_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_power_dependency_label,
                hint: context.l10n.emergency_plan_power_dependency_hint,
                controller: powerDependencyController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_home_entry_label,
                hint: context.l10n.emergency_plan_home_entry_hint,
                controller: homeEntryController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_sensory_sensitivities_label,
                hint: context.l10n.emergency_plan_sensory_sensitivities_hint,
                controller: sensorySensitivitiesController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_preferred_language_label,
                hint: context.l10n.emergency_plan_preferred_language_hint,
                controller: preferredLanguageController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label:
                    context.l10n.emergency_plan_emergency_contacts_access_label,
                hint:
                    context.l10n.emergency_plan_emergency_contacts_access_hint,
                controller: emergencyContactsAccessController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Basic & Medical Snapshot
          InfoCard(
            title: context.l10n.emergency_plan_basic_medical_snapshot_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_health_needs_label,
                hint: context.l10n.emergency_plan_health_needs_hint,
                controller: healthNeedsController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_medication_supply_label,
                hint: context.l10n.emergency_plan_medication_supply_hint,
                controller: medicationAndSupplyController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_require_refrigeration_label,
                hint: context.l10n.emergency_plan_require_refrigeration_hint,
                controller: requireRefrigerationController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_critical_survival_label,
                hint: context.l10n.emergency_plan_critical_survival_hint,
                controller: criticalToSurvivalController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_how_long_without_meds_label,
                hint: context.l10n.emergency_plan_how_long_without_meds_hint,
                controller: howLongWithoutMedicationController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Power & Equipment
          InfoCard(
            title: context.l10n.emergency_plan_power_equipment_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_rely_power_equip_label,
                hint: context.l10n.emergency_plan_rely_power_equip_hint,
                controller: relyOnPowerEquipController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_hours_backup_power_label,
                hint: context.l10n.emergency_plan_hours_backup_power_hint,
                controller: hoursOfBackupPowerController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_power_registered_label,
                hint: context.l10n.emergency_plan_power_registered_hint,
                controller: powerDependencyRegisteredController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_assistive_equip_label,
                hint: context.l10n.emergency_plan_assistive_equip_hint,
                controller: assistiveEquipController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_spare_parts_label,
                hint: context.l10n.emergency_plan_spare_parts_hint,
                controller: sparePartController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Personal Care & Support
          InfoCard(
            title: context.l10n.emergency_plan_personal_care_support_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_daily_activities_label,
                hint: context.l10n.emergency_plan_daily_activities_hint,
                controller: dailyActivitiesController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_critical_supports_label,
                hint: context.l10n.emergency_plan_critical_supports_hint,
                controller: criticalSupportsController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_support_provider_label,
                hint: context.l10n.emergency_plan_support_provider_hint,
                controller: supportProviderController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_backup_support_plan_label,
                hint: context.l10n.emergency_plan_backup_support_plan_hint,
                controller: backupSupportPlanController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Communication
          InfoCard(
            title: context.l10n.emergency_plan_communication_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_best_communication_label,
                hint: context.l10n.emergency_plan_best_communication_hint,
                controller: bestCommunicationMethodController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_responder_notes_label,
                hint: context.l10n.emergency_plan_responder_notes_hint,
                controller: responderCommunicationNotesController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_backup_communication_label,
                hint: context.l10n.emergency_plan_backup_communication_hint,
                controller: backupCommunicationMethodController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Living Situation & Utilities
          InfoCard(
            title: context.l10n.emergency_plan_living_situation_utilities_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_home_exits_label,
                hint: context.l10n.emergency_plan_home_exits_hint,
                controller: homeExitsController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_utility_shutoffs_label,
                hint: context.l10n.emergency_plan_utility_shutoffs_hint,
                controller: utilityShutoffsController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_emergency_grab_bag_label,
                hint: context.l10n.emergency_plan_emergency_grab_bag_hint,
                controller: emergencyGrabBagController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Food, Water & Supplies
          InfoCard(
            title: context.l10n.emergency_plan_food_water_supplies_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_food_supply_label,
                hint: context.l10n.emergency_plan_food_supply_hint,
                controller: foodSupplyController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_water_supply_label,
                hint: context.l10n.emergency_plan_water_supply_hint,
                controller: waterSupplyController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_dietary_needs_label,
                hint: context.l10n.emergency_plan_dietary_needs_hint,
                controller: dietaryNeedsController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Evacuation Planning
          InfoCard(
            title: context.l10n.emergency_plan_evacuation_planning_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_evacuation_triggers_label,
                hint: context.l10n.emergency_plan_evacuation_triggers_hint,
                controller: evacuationTriggersController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_evacuation_helper_label,
                hint: context.l10n.emergency_plan_evacuation_helper_hint,
                controller: evacuationHelperController,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),

          /// Pets & Assistance Animals
          InfoCard(
            title: context.l10n.emergency_plan_pets_assistance_animals_title,
            children: [
              InfoTextField(
                label: context.l10n.emergency_plan_pets_info_label,
                hint: context.l10n.emergency_plan_pets_info_hint,
                controller: petsInfoController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_pet_supplies_label,
                hint: context.l10n.emergency_plan_pet_supplies_hint,
                controller: petSuppliesController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_pet_care_provider_label,
                hint: context.l10n.emergency_plan_pet_care_provider_hint,
                controller: petCareProviderController,
                textInputAction: TextInputAction.next,
              ),
              InfoTextField(
                label: context.l10n.emergency_plan_pet_transport_label,
                hint: context.l10n.emergency_plan_pet_transport_hint,
                controller: petTransportController,
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),
          CommonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Emergency Contacts",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (!isAddingContact.value)
                      ElevatedButton(
                        onPressed: () {
                          isAddingContact.value = true;
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.emergencyPlanColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text("Add Contact"),
                      ),
                  ],
                ),
                if (emergencyContacts.value.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ...emergencyContacts.value.map((contact) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(contact['name'] ?? ''),
                      subtitle: Text('${contact['relation'] ?? ''} • ${contact['phone'] ?? ''}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          emergencyContacts.value = List.from(emergencyContacts.value)..remove(contact);
                        },
                      ),
                    );
                  }),
                ],
                if (isAddingContact.value) ...[
                  const SizedBox(height: 16),
                  ContactForm(
                    onCancel: () {
                      isAddingContact.value = false;
                    },
                    onSave: (contact) {
                      emergencyContacts.value = [...emergencyContacts.value, contact];
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
