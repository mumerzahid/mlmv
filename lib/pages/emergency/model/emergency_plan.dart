class EmergencyContact {
  final String name;
  final String relation;
  final String email;
  final String phone;

  const EmergencyContact({
    this.name = '',
    this.relation = '',
    this.email = '',
    this.phone = '',
  });

  EmergencyContact copyWith({
    String? name,
    String? relation,
    String? email,
    String? phone,
  }) {
    return EmergencyContact(
      name: name ?? this.name,
      relation: relation ?? this.relation,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'relation': relation,
        'email': email,
        'phone': phone,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        name: json['name'] as String? ?? '',
        relation: json['relation'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
      );
}

class EmergencyPlan {
  // Primary Info
  final String fullName;
  final String preferredName;
  final String region;

  // Support & Accessibility
  final String communicationNeeds;
  final String mobilityNeeds;
  final String medicalConditions;
  final String medications;

  // Additional Details
  final String powerDependency;
  final String homeEntry;
  final String sensorySensitivities;
  final String preferredLanguage;
  final String emergencyContactsAccess;

  // Basic & Medical Snapshot
  final String healthNeeds;
  final String medicationSupply;
  final String requireRefrigeration;
  final String criticalToSurvival;
  final String howLongWithoutMeds;

  // Power & Equipment
  final String relyOnPowerEquip;
  final String hoursOfBackupPower;
  final String powerRegistered;
  final String assistiveEquip;
  final String spareParts;

  // Personal Care & Support
  final String dailyActivities;
  final String criticalSupports;
  final String supportProvider;
  final String backupSupportPlan;

  // Communication
  final String bestCommunication;
  final String responderNotes;
  final String backupCommunication;

  // Living Situation & Utilities
  final String homeExits;
  final String utilityShutoffs;
  final String emergencyGrabBag;

  // Food, Water & Supplies
  final String foodSupply;
  final String waterSupply;
  final String dietaryNeeds;

  // Evacuation Planning
  final String evacuationTriggers;
  final String evacuationHelper;

  // Pets & Assistance Animals
  final String petsInfo;
  final String petSupplies;
  final String petCareProvider;
  final String petTransport;

  // Contacts
  final List<EmergencyContact> contacts;

  // Incident Type
  final String selectedIncident;

  const EmergencyPlan({
    this.fullName = '',
    this.preferredName = '',
    this.region = '',
    this.communicationNeeds = '',
    this.mobilityNeeds = '',
    this.medicalConditions = '',
    this.medications = '',
    this.powerDependency = '',
    this.homeEntry = '',
    this.sensorySensitivities = '',
    this.preferredLanguage = '',
    this.emergencyContactsAccess = '',
    this.healthNeeds = '',
    this.medicationSupply = '',
    this.requireRefrigeration = '',
    this.criticalToSurvival = '',
    this.howLongWithoutMeds = '',
    this.relyOnPowerEquip = '',
    this.hoursOfBackupPower = '',
    this.powerRegistered = '',
    this.assistiveEquip = '',
    this.spareParts = '',
    this.dailyActivities = '',
    this.criticalSupports = '',
    this.supportProvider = '',
    this.backupSupportPlan = '',
    this.bestCommunication = '',
    this.responderNotes = '',
    this.backupCommunication = '',
    this.homeExits = '',
    this.utilityShutoffs = '',
    this.emergencyGrabBag = '',
    this.foodSupply = '',
    this.waterSupply = '',
    this.dietaryNeeds = '',
    this.evacuationTriggers = '',
    this.evacuationHelper = '',
    this.petsInfo = '',
    this.petSupplies = '',
    this.petCareProvider = '',
    this.petTransport = '',
    this.contacts = const [],
    this.selectedIncident = '',
  });

  EmergencyPlan copyWith({
    String? fullName,
    String? preferredName,
    String? region,
    String? communicationNeeds,
    String? mobilityNeeds,
    String? medicalConditions,
    String? medications,
    String? powerDependency,
    String? homeEntry,
    String? sensorySensitivities,
    String? preferredLanguage,
    String? emergencyContactsAccess,
    String? healthNeeds,
    String? medicationSupply,
    String? requireRefrigeration,
    String? criticalToSurvival,
    String? howLongWithoutMeds,
    String? relyOnPowerEquip,
    String? hoursOfBackupPower,
    String? powerRegistered,
    String? assistiveEquip,
    String? spareParts,
    String? dailyActivities,
    String? criticalSupports,
    String? supportProvider,
    String? backupSupportPlan,
    String? bestCommunication,
    String? responderNotes,
    String? backupCommunication,
    String? homeExits,
    String? utilityShutoffs,
    String? emergencyGrabBag,
    String? foodSupply,
    String? waterSupply,
    String? dietaryNeeds,
    String? evacuationTriggers,
    String? evacuationHelper,
    String? petsInfo,
    String? petSupplies,
    String? petCareProvider,
    String? petTransport,
    List<EmergencyContact>? contacts,
    String? selectedIncident,
  }) {
    return EmergencyPlan(
      fullName: fullName ?? this.fullName,
      preferredName: preferredName ?? this.preferredName,
      region: region ?? this.region,
      communicationNeeds: communicationNeeds ?? this.communicationNeeds,
      mobilityNeeds: mobilityNeeds ?? this.mobilityNeeds,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      medications: medications ?? this.medications,
      powerDependency: powerDependency ?? this.powerDependency,
      homeEntry: homeEntry ?? this.homeEntry,
      sensorySensitivities: sensorySensitivities ?? this.sensorySensitivities,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      emergencyContactsAccess: emergencyContactsAccess ?? this.emergencyContactsAccess,
      healthNeeds: healthNeeds ?? this.healthNeeds,
      medicationSupply: medicationSupply ?? this.medicationSupply,
      requireRefrigeration: requireRefrigeration ?? this.requireRefrigeration,
      criticalToSurvival: criticalToSurvival ?? this.criticalToSurvival,
      howLongWithoutMeds: howLongWithoutMeds ?? this.howLongWithoutMeds,
      relyOnPowerEquip: relyOnPowerEquip ?? this.relyOnPowerEquip,
      hoursOfBackupPower: hoursOfBackupPower ?? this.hoursOfBackupPower,
      powerRegistered: powerRegistered ?? this.powerRegistered,
      assistiveEquip: assistiveEquip ?? this.assistiveEquip,
      spareParts: spareParts ?? this.spareParts,
      dailyActivities: dailyActivities ?? this.dailyActivities,
      criticalSupports: criticalSupports ?? this.criticalSupports,
      supportProvider: supportProvider ?? this.supportProvider,
      backupSupportPlan: backupSupportPlan ?? this.backupSupportPlan,
      bestCommunication: bestCommunication ?? this.bestCommunication,
      responderNotes: responderNotes ?? this.responderNotes,
      backupCommunication: backupCommunication ?? this.backupCommunication,
      homeExits: homeExits ?? this.homeExits,
      utilityShutoffs: utilityShutoffs ?? this.utilityShutoffs,
      emergencyGrabBag: emergencyGrabBag ?? this.emergencyGrabBag,
      foodSupply: foodSupply ?? this.foodSupply,
      waterSupply: waterSupply ?? this.waterSupply,
      dietaryNeeds: dietaryNeeds ?? this.dietaryNeeds,
      evacuationTriggers: evacuationTriggers ?? this.evacuationTriggers,
      evacuationHelper: evacuationHelper ?? this.evacuationHelper,
      petsInfo: petsInfo ?? this.petsInfo,
      petSupplies: petSupplies ?? this.petSupplies,
      petCareProvider: petCareProvider ?? this.petCareProvider,
      petTransport: petTransport ?? this.petTransport,
      contacts: contacts ?? this.contacts,
      selectedIncident: selectedIncident ?? this.selectedIncident,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'preferredName': preferredName,
        'region': region,
        'communicationNeeds': communicationNeeds,
        'mobilityNeeds': mobilityNeeds,
        'medicalConditions': medicalConditions,
        'medications': medications,
        'powerDependency': powerDependency,
        'homeEntry': homeEntry,
        'sensorySensitivities': sensorySensitivities,
        'preferredLanguage': preferredLanguage,
        'emergencyContactsAccess': emergencyContactsAccess,
        'healthNeeds': healthNeeds,
        'medicationSupply': medicationSupply,
        'requireRefrigeration': requireRefrigeration,
        'criticalToSurvival': criticalToSurvival,
        'howLongWithoutMeds': howLongWithoutMeds,
        'relyOnPowerEquip': relyOnPowerEquip,
        'hoursOfBackupPower': hoursOfBackupPower,
        'powerRegistered': powerRegistered,
        'assistiveEquip': assistiveEquip,
        'spareParts': spareParts,
        'dailyActivities': dailyActivities,
        'criticalSupports': criticalSupports,
        'supportProvider': supportProvider,
        'backupSupportPlan': backupSupportPlan,
        'bestCommunication': bestCommunication,
        'responderNotes': responderNotes,
        'backupCommunication': backupCommunication,
        'homeExits': homeExits,
        'utilityShutoffs': utilityShutoffs,
        'emergencyGrabBag': emergencyGrabBag,
        'foodSupply': foodSupply,
        'waterSupply': waterSupply,
        'dietaryNeeds': dietaryNeeds,
        'evacuationTriggers': evacuationTriggers,
        'evacuationHelper': evacuationHelper,
        'petsInfo': petsInfo,
        'petSupplies': petSupplies,
        'petCareProvider': petCareProvider,
        'petTransport': petTransport,
        'contacts': contacts.map((c) => c.toJson()).toList(),
        'selectedIncident': selectedIncident,
      };

  factory EmergencyPlan.fromJson(Map<String, dynamic> json) => EmergencyPlan(
        fullName: json['fullName'] as String? ?? '',
        preferredName: json['preferredName'] as String? ?? '',
        region: json['region'] as String? ?? '',
        communicationNeeds: json['communicationNeeds'] as String? ?? '',
        mobilityNeeds: json['mobilityNeeds'] as String? ?? '',
        medicalConditions: json['medicalConditions'] as String? ?? '',
        medications: json['medications'] as String? ?? '',
        powerDependency: json['powerDependency'] as String? ?? '',
        homeEntry: json['homeEntry'] as String? ?? '',
        sensorySensitivities: json['sensorySensitivities'] as String? ?? '',
        preferredLanguage: json['preferredLanguage'] as String? ?? '',
        emergencyContactsAccess: json['emergencyContactsAccess'] as String? ?? '',
        healthNeeds: json['healthNeeds'] as String? ?? '',
        medicationSupply: json['medicationSupply'] as String? ?? '',
        requireRefrigeration: json['requireRefrigeration'] as String? ?? '',
        criticalToSurvival: json['criticalToSurvival'] as String? ?? '',
        howLongWithoutMeds: json['howLongWithoutMeds'] as String? ?? '',
        relyOnPowerEquip: json['relyOnPowerEquip'] as String? ?? '',
        hoursOfBackupPower: json['hoursOfBackupPower'] as String? ?? '',
        powerRegistered: json['powerRegistered'] as String? ?? '',
        assistiveEquip: json['assistiveEquip'] as String? ?? '',
        spareParts: json['spareParts'] as String? ?? '',
        dailyActivities: json['dailyActivities'] as String? ?? '',
        criticalSupports: json['criticalSupports'] as String? ?? '',
        supportProvider: json['supportProvider'] as String? ?? '',
        backupSupportPlan: json['backupSupportPlan'] as String? ?? '',
        bestCommunication: json['bestCommunication'] as String? ?? '',
        responderNotes: json['responderNotes'] as String? ?? '',
        backupCommunication: json['backupCommunication'] as String? ?? '',
        homeExits: json['homeExits'] as String? ?? '',
        utilityShutoffs: json['utilityShutoffs'] as String? ?? '',
        emergencyGrabBag: json['emergencyGrabBag'] as String? ?? '',
        foodSupply: json['foodSupply'] as String? ?? '',
        waterSupply: json['waterSupply'] as String? ?? '',
        dietaryNeeds: json['dietaryNeeds'] as String? ?? '',
        evacuationTriggers: json['evacuationTriggers'] as String? ?? '',
        evacuationHelper: json['evacuationHelper'] as String? ?? '',
        petsInfo: json['petsInfo'] as String? ?? '',
        petSupplies: json['petSupplies'] as String? ?? '',
        petCareProvider: json['petCareProvider'] as String? ?? '',
        petTransport: json['petTransport'] as String? ?? '',
        selectedIncident: json['selectedIncident'] as String? ?? '',
        contacts: (json['contacts'] as List<dynamic>?)
                ?.map((e) => EmergencyContact.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
