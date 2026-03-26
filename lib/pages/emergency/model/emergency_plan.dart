import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_contact.dart';

export 'package:peer_support_mlmv/pages/emergency/model/emergency_contact.dart';


part 'emergency_plan.freezed.dart';
part 'emergency_plan.g.dart';

@freezed
class EmergencyPlan with _$EmergencyPlan {

  const factory EmergencyPlan({

    // Primary Info
    @Default('') String fullName,
    @Default('') String preferredName,
    @Default('') String region,

    // Support & Accessibility
    @Default('') String communicationNeeds,
    @Default('') String mobilityNeeds,
    @Default('') String medicalConditions,
    @Default('') String medications,

    // Additional Details
    @Default('') String powerDependency,
    @Default('') String homeEntry,
    @Default('') String sensorySensitivities,
    @Default('') String preferredLanguage,
    @Default('') String emergencyContactsAccess,

    // Basic & Medical Snapshot
    @Default('') String healthNeeds,
    @Default('') String medicationSupply,
    @Default('') String requireRefrigeration,
    @Default('') String criticalToSurvival,
    @Default('') String howLongWithoutMeds,

    // Power & Equipment
    @Default('') String relyOnPowerEquip,
    @Default('') String hoursOfBackupPower,
    @Default('') String powerRegistered,
    @Default('') String assistiveEquip,
    @Default('') String spareParts,

    // Personal Care & Support
    @Default('') String dailyActivities,
    @Default('') String criticalSupports,
    @Default('') String supportProvider,
    @Default('') String backupSupportPlan,

    // Communication
    @Default('') String bestCommunication,
    @Default('') String responderNotes,
    @Default('') String backupCommunication,

    // Living Situation & Utilities
    @Default('') String homeExits,
    @Default('') String utilityShutoffs,
    @Default('') String emergencyGrabBag,

    // Food, Water & Supplies
    @Default('') String foodSupply,
    @Default('') String waterSupply,
    @Default('') String dietaryNeeds,

    // Evacuation Planning
    @Default('') String evacuationTriggers,
    @Default('') String evacuationHelper,

    // Pets & Assistance Animals
    @Default('') String petsInfo,
    @Default('') String petSupplies,
    @Default('') String petCareProvider,
    @Default('') String petTransport,

    // Contacts
    @Default([]) List<EmergencyContact> contacts,

    // Incident Type
    @Default('') String selectedIncident,
  }) = _EmergencyPlan;

  factory EmergencyPlan.fromJson(Map<String, dynamic> json) =>
      _$EmergencyPlanFromJson(json);
}
