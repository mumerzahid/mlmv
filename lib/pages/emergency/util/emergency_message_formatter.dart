import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/emergency_tab_sections/incident_selector_section.dart';

class EmergencyMessageFormatter {
  static String formatFullMessage(
    BuildContext context,
    EmergencyPlan plan, {
    String whoAreYouWith = '',
    String currentSituation = '',
    String selectedIncident = '',
    String currentLocationAddress = 'Unknown',
    List<EmergencyContact> temporaryContacts = const [],
  }) {
    final l10n = context.l10n;
    final buffer = StringBuffer();

    // 1. Header
    buffer.writeln("[EMERGENCY] Emergency User Needs Help");

    // 2. Incident Info
    final localizedIncident = IncidentSelector.getLocalizedIncidentType(
      context,
      selectedIncident.isNotEmpty ? selectedIncident : 'Other',
    );

    buffer.writeln("Type: $localizedIncident");

    // Use dynamic status based on user input
    final statusText = whoAreYouWith.trim().isNotEmpty
        ? "With ${whoAreYouWith.trim()}"
        : "With unknown";
    buffer.writeln("STATUS: $statusText");
    // use dynamic current situation based on user input
    final contextText = currentSituation.trim().isNotEmpty
        ? currentSituation.trim()
        : "No additional details provided";
    buffer.writeln("CONTEXT: $contextText");
    buffer.writeln("LOCATION: $currentLocationAddress");
    buffer.writeln();

    // 3. User Primary Info
    if (plan.fullName.isNotEmpty ||
        plan.preferredName.isNotEmpty ||
        plan.region.isNotEmpty) {
      buffer.writeln("--- USER INFO ---");
      if (plan.fullName.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_full_name_label}: ${plan.fullName}",);
      }
      if (plan.preferredName.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_preferred_name_label}: ${plan.preferredName}",);
      }
      if (plan.region.isNotEmpty) {
        buffer.writeln("${l10n.emergency_plan_region_label}: ${plan.region}");
      }
      buffer.writeln();
    }

    // 4. Support & Accessibility
    if (_hasAny(plan, [
      plan.communicationNeeds,
      plan.mobilityNeeds,
      plan.medicalConditions,
      plan.medications,
    ])) {
      buffer.writeln("--- SUPPORT & ACCESSIBILITY ---");
      if (plan.communicationNeeds.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_communication_needs_label}: ${plan.communicationNeeds}",);
      }
      if (plan.mobilityNeeds.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_mobility_needs_label}: ${plan.mobilityNeeds}",);
      }
      if (plan.medicalConditions.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_medical_conditions_label}: ${plan.medicalConditions}",);
      }
      if (plan.medications.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_medications_label}: ${plan.medications}",);
      }
      buffer.writeln();
    }

    // 5. Additional Details
    if (_hasAny(plan, [
      plan.powerDependency,
      plan.homeEntry,
      plan.sensorySensitivities,
      plan.preferredLanguage,
      plan.emergencyContactsAccess,
    ])) {
      buffer.writeln("--- ADDITIONAL DETAILS ---");
      if (plan.powerDependency.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_power_dependency_label}: ${plan.powerDependency}",);
      }
      if (plan.homeEntry.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_home_entry_label}: ${plan.homeEntry}",);
      }
      if (plan.sensorySensitivities.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_sensory_sensitivities_label}: ${plan.sensorySensitivities}",);
      }
      if (plan.preferredLanguage.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_preferred_language_label}: ${plan.preferredLanguage}",);
      }
      if (plan.emergencyContactsAccess.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_emergency_contacts_access_label}: ${plan.emergencyContactsAccess}",);
      }
      buffer.writeln();
    }

    // 6. Medical Snapshot
    if (_hasAny(plan, [
      plan.healthNeeds,
      plan.medicationSupply,
      plan.requireRefrigeration,
      plan.criticalToSurvival,
      plan.howLongWithoutMeds,
    ])) {
      buffer.writeln("--- MEDICAL SNAPSHOT ---");
      if (plan.healthNeeds.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_health_needs_label}: ${plan.healthNeeds}",);
      }
      if (plan.medicationSupply.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_medication_supply_label}: ${plan.medicationSupply}",);
      }
      if (plan.requireRefrigeration.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_require_refrigeration_label}: ${plan.requireRefrigeration}",);
      }
      if (plan.criticalToSurvival.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_critical_survival_label}: ${plan.criticalToSurvival}",);
      }
      if (plan.howLongWithoutMeds.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_how_long_without_meds_label}: ${plan.howLongWithoutMeds}",);
      }
      buffer.writeln();
    }

    // 7. Power & Equipment
    if (_hasAny(plan, [
      plan.relyOnPowerEquip,
      plan.hoursOfBackupPower,
      plan.powerRegistered,
      plan.assistiveEquip,
      plan.spareParts,
    ])) {
      buffer.writeln("--- POWER & EQUIPMENT ---");
      if (plan.relyOnPowerEquip.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_rely_power_equip_label}: ${plan.relyOnPowerEquip}",);
      }
      if (plan.hoursOfBackupPower.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_hours_backup_power_label}: ${plan.hoursOfBackupPower}",);
      }
      if (plan.powerRegistered.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_power_registered_label}: ${plan.powerRegistered}",);
      }
      if (plan.assistiveEquip.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_assistive_equip_label}: ${plan.assistiveEquip}",);
      }
      if (plan.spareParts.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_spare_parts_label}: ${plan.spareParts}",);
      }
      buffer.writeln();
    }

    // 8. Personal Care
    if (_hasAny(plan, [
      plan.dailyActivities,
      plan.criticalSupports,
      plan.supportProvider,
      plan.backupSupportPlan,
    ])) {
      buffer.writeln("--- PERSONAL CARE ---");
      if (plan.dailyActivities.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_daily_activities_label}: ${plan.dailyActivities}",);
      }
      if (plan.criticalSupports.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_critical_supports_label}: ${plan.criticalSupports}",);
      }
      if (plan.supportProvider.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_support_provider_label}: ${plan.supportProvider}",);
      }
      if (plan.backupSupportPlan.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_backup_support_plan_label}: ${plan.backupSupportPlan}",);
      }
      buffer.writeln();
    }

    // 9. Communication Plan
    if (_hasAny(plan, [
      plan.bestCommunication,
      plan.responderNotes,
      plan.backupCommunication,
    ])) {
      buffer.writeln("--- COMMUNICATION ---");
      if (plan.bestCommunication.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_best_communication_label}: ${plan.bestCommunication}",);
      }
      if (plan.responderNotes.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_responder_notes_label}: ${plan.responderNotes}",);
      }
      if (plan.backupCommunication.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_backup_communication_label}: ${plan.backupCommunication}",);
      }
      buffer.writeln();
    }

    // 10. Living Situation
    if (_hasAny(plan, [
      plan.homeExits,
      plan.utilityShutoffs,
      plan.emergencyGrabBag,
    ])) {
      buffer.writeln("--- LIVING SITUATION ---");
      if (plan.homeExits.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_home_exits_label}: ${plan.homeExits}",);
      }
      if (plan.utilityShutoffs.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_utility_shutoffs_label}: ${plan.utilityShutoffs}",);
      }
      if (plan.emergencyGrabBag.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_emergency_grab_bag_label}: ${plan.emergencyGrabBag}",);
      }
      buffer.writeln();
    }

    // 11. Food & Water
    if (_hasAny(plan, [
      plan.foodSupply,
      plan.waterSupply,
      plan.dietaryNeeds,
    ])) {
      buffer.writeln("--- FOOD & WATER ---");
      if (plan.foodSupply.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_food_supply_label}: ${plan.foodSupply}",);
      }
      if (plan.waterSupply.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_water_supply_label}: ${plan.waterSupply}",);
      }
      if (plan.dietaryNeeds.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_dietary_needs_label}: ${plan.dietaryNeeds}",);
      }
      buffer.writeln();
    }

    // 12. Evacuation
    if (_hasAny(plan, [
      plan.evacuationTriggers,
      plan.evacuationHelper,
    ])) {
      buffer.writeln("--- EVACUATION ---");
      if (plan.evacuationTriggers.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_evacuation_triggers_label}: ${plan.evacuationTriggers}",);
      }
      if (plan.evacuationHelper.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_evacuation_helper_label}: ${plan.evacuationHelper}",);
      }
      buffer.writeln();
    }

    // 13. Pets
    if (_hasAny(plan, [
      plan.petsInfo,
      plan.petSupplies,
      plan.petCareProvider,
      plan.petTransport,
    ])) {
      buffer.writeln("--- PETS & ASSISTANCE ANIMALS ---");
      if (plan.petsInfo.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_pets_info_label}: ${plan.petsInfo}",);
      }
      if (plan.petSupplies.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_pet_supplies_label}: ${plan.petSupplies}",);
      }
      if (plan.petCareProvider.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_pet_care_provider_label}: ${plan.petCareProvider}",);
      }
      if (plan.petTransport.isNotEmpty) {
        buffer.writeln(
            "${l10n.emergency_plan_pet_transport_label}: ${plan.petTransport}",);
      }
      buffer.writeln();
    }

    // 14. Contacts
    if (plan.contacts.isNotEmpty || temporaryContacts.isNotEmpty) {
      buffer.writeln("--- CONTACTS ---");
      for (final contact in plan.contacts) {
        buffer.writeln(
            "${contact.name} (${contact.relation}): ${contact.phone}${contact.email.isNotEmpty ? ' | ${contact.email}' : ''}",);
      }
      for (final tempContact in temporaryContacts) {
        buffer.writeln(
            "${tempContact.name} (Temporary ${tempContact.relation}): ${tempContact.phone}${tempContact.email.isNotEmpty ? ' | ${tempContact.email}' : ''}",);
      }
    }

    return buffer.toString().trim();
  }

  static bool _hasAny(EmergencyPlan plan, List<String> fields) {
    return fields.any((f) => f.isNotEmpty);
  }
}
