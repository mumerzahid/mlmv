import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/l10n/__generated__/l10n_en.dart';

enum TagCategory implements Comparable<TagCategory> {
  Assistance([
    Tag.AlcoholSupport,
    Tag.DisabilityRights,
    Tag.Dpa,
    Tag.EnablingGoodLives,
    Tag.Esol,
    Tag.HumanRights,
    Tag.IndividualisedFunding,
    Tag.Mentoring,
    Tag.SelfAdvocacy,
    Tag.Supervision,
    Tag.SupporterTraining,
    Tag.Winz,
    Tag.WomensRights,
    Tag.YouthWork,
  ]),

  Disability([
    Tag.AccessMatters,
    Tag.Accessibility,
    Tag.Adhd,
    Tag.Autism,
    Tag.Blind,
    Tag.BlindLowVisionNz,
    Tag.CardiacAndJointsInvolvement,
    Tag.DeafAndBlind,
    Tag.DisabilityAcc,
    Tag.DisabilitySector,
    Tag.Dyspraxia,
    Tag.ExoticRareCondition,
    Tag.HearingLoss,
    Tag.IndependentLiving,
    Tag.LearningDifficulties,
    Tag.MentalHealth,
    Tag.Mobility,
    Tag.Neurodiversity,
    Tag.Neuromuscular,
    Tag.NonSpeaking,
    Tag.Paraplegic,
    Tag.SpinalCordInjuries,
    Tag.VisionImpaired,
  ]),

  Knowledge([
    Tag.Animals,
    Tag.Aquariums,
    Tag.Baking,
    Tag.Bureaucracy,
    Tag.BusinessStartup,
    Tag.Cooking,
    Tag.EglBudget,
    Tag.Employment,
    Tag.Facilitation,
    Tag.Finance,
    Tag.GovernmentAgenciesSystems,
    Tag.IhcVolunteering,
    Tag.JobSearch,
    Tag.Literacy,
    Tag.Military,
    Tag.Modelling,
    Tag.NgoSupportVolunteering,
    Tag.Philosophy,
    Tag.Politics,
    Tag.Psychology,
    Tag.Research,
    Tag.Study,
    Tag.Teaching,
    Tag.TeTiritiOWaitangi,
    Tag.Volunteering,
  ]),

  Culture([
    Tag.Arts,
    Tag.Carer,
    Tag.Music,
    Tag.Parent,
    Tag.SocialGroups,
    Tag.Socialising,
    Tag.TangataWhaikahaMaori,
    Tag.TeAoMaori,
  ]),

  Sport([
    Tag.DisabilityGolfNZ,
    Tag.ExerciseAndSport,
    Tag.Golf,
    Tag.GroupFitness,
    Tag.HikingOutdoors,
    Tag.WheelchairRugby,
  ]);

  @override
  int compareTo(TagCategory other) => name.compareTo(other.name);

  final List<Tag> tags;

  const TagCategory(this.tags);

  String getLabel(AppLocalizations l10n) => switch (this) {
        Assistance => l10n.assistance,
        Disability => l10n.disability,
        Knowledge => l10n.knowledge,
        Culture => l10n.culture,
        Sport => l10n.sport,
      };

  // String get label => name.toUpperFirstCase();
  IconData get icon => switch (this) {
        Assistance => Icons.accessibility_new,
        Disability => Icons.accessible,
        Knowledge => Icons.book,
        Culture => Icons.people,
        Sport => Icons.sports_rugby,
      };
}

enum Tag implements Comparable<Tag> {
  AccessMatters,
  Accessibility,
  Adhd,
  AlcoholSupport,
  Animals,
  Aquariums,
  Arts,
  Autism,
  Baking,
  Blind,
  BlindLowVisionNz,
  Bureaucracy,
  BusinessStartup,
  CardiacAndJointsInvolvement,
  Carer,
  Cooking,
  DeafAndBlind,
  DisabilityAcc,
  DisabilityGolfNZ,
  DisabilityRights,
  DisabilitySector,
  Dpa,
  Dyspraxia,
  EglBudget,
  Employment,
  EnablingGoodLives,
  Esol,
  ExerciseAndSport,
  ExoticRareCondition,
  Facilitation,
  Finance,
  GovernmentAgenciesSystems,
  GroupFitness,
  Golf,
  HearingLoss,
  HikingOutdoors,
  HumanRights,
  IhcVolunteering,
  IndependentLiving,
  IndividualisedFunding,
  JobSearch,
  LearningDifficulties,
  Literacy,
  MentalHealth,
  Mentoring,
  Military,
  Mobility,
  Modelling,
  Music,
  Neurodiversity,
  Neuromuscular,
  NgoSupportVolunteering,
  NonSpeaking,
  Parent,
  Paraplegic,
  Politics,
  Philosophy,
  Psychology,
  Research,
  SelfAdvocacy,
  SocialGroups,
  Socialising,
  SpinalCordInjuries,
  Study,
  Supervision,
  SupporterTraining,
  TangataWhaikahaMaori,
  Teaching,
  TeAoMaori,
  TeTiritiOWaitangi,
  VisionImpaired,
  Volunteering,
  WheelchairRugby,
  Winz,
  WomensRights,
  YouthWork;

  const Tag();

  @override
  int compareTo(Tag other) => name.compareTo(other.name);

  String getLabel(AppLocalizations l10n) => switch (this) {
        AccessMatters => l10n.access_matters,
        Accessibility => l10n.accessibility,
        Adhd => l10n.adhd,
        AlcoholSupport => l10n.alcohol_support,
        Animals => l10n.animals,
        Aquariums => l10n.aquariums,
        Arts => l10n.arts,
        Autism => l10n.autism,
        Baking => l10n.baking,
        Blind => l10n.blind,
        BlindLowVisionNz => l10n.blind_low_vision_nz,
        Bureaucracy => l10n.bureaucracy,
        BusinessStartup => l10n.business_startup,
        CardiacAndJointsInvolvement => l10n.cardiac_and_joints_involvement,
        Carer => l10n.carer,
        Cooking => l10n.cooking,
        DeafAndBlind => l10n.deaf_and_blind,
        DisabilityAcc => l10n.disability_acc,
        DisabilityGolfNZ => l10n.disability_golf_nz,
        DisabilityRights => l10n.disability_rights,
        DisabilitySector => l10n.disability_sector,
        Dpa => l10n.dpa,
        Dyspraxia => l10n.dyspraxia,
        EglBudget => l10n.egl_budget,
        Employment => l10n.employment,
        EnablingGoodLives => l10n.enabling_good_lives,
        Esol => l10n.esol,
        ExerciseAndSport => l10n.exercise_and_sport,
        ExoticRareCondition => l10n.exotic_rare_condition,
        Facilitation => l10n.facilitation,
        Finance => l10n.finance,
        GovernmentAgenciesSystems => l10n.government_agencies_systems,
        GroupFitness => l10n.group_fitness,
        Golf => l10n.golf,
        HearingLoss => l10n.hearing_loss,
        HikingOutdoors => l10n.hiking_outdoors,
        HumanRights => l10n.human_rights,
        IhcVolunteering => l10n.ihc_volunteering,
        IndependentLiving => l10n.independent_living,
        IndividualisedFunding => l10n.individualised_funding,
        JobSearch => l10n.job_search,
        LearningDifficulties => l10n.learning_difficulties,
        Literacy => l10n.literacy,
        MentalHealth => l10n.mental_health,
        Mentoring => l10n.mentoring,
        Military => l10n.military,
        Mobility => l10n.mobility,
        Modelling => l10n.modelling,
        Music => l10n.music,
        Neurodiversity => l10n.neurodiversity,
        Neuromuscular => l10n.neuromuscular,
        NgoSupportVolunteering => l10n.ngo_support_volunteering,
        NonSpeaking => l10n.non_speaking,
        Parent => l10n.parent,
        Paraplegic => l10n.paraplegic,
        Politics => l10n.politics,
        Philosophy => l10n.philosophy,
        Psychology => l10n.psychology,
        Research => l10n.research,
        SelfAdvocacy => l10n.self_advocacy,
        SocialGroups => l10n.social_groups,
        Socialising => l10n.socialising,
        SpinalCordInjuries => l10n.spinal_cord_injuries,
        Study => l10n.study,
        Supervision => l10n.supervision,
        SupporterTraining => l10n.supporter_training,
        TangataWhaikahaMaori => l10n.tangata_whaikaha_maori,
        Teaching => l10n.teaching,
        TeAoMaori => l10n.te_ao_maori,
        TeTiritiOWaitangi => l10n.te_tiriti_o_waitangi,
        VisionImpaired => l10n.vision_impaired,
        Volunteering => l10n.volunteering,
        WheelchairRugby => l10n.wheelchair_rugby,
        Winz => l10n.winz,
        WomensRights => l10n.womens_rights,
        YouthWork => l10n.youth_work
      };

  String get tagID => getLabel(AppLocalizationsEn());
}

//Any time we change names, we must add the old name here to ensure that the old name is still recognised
Tag? parseOldVersion(String simplifiedName) => switch (simplifiedName) {
      "advocacy" => Tag.SelfAdvocacy,
      "asperger's" => Tag.Autism,
      "sport" => Tag.ExerciseAndSport,
      _ => null,
    };

String simplifyTagName(String name) => name.toLowerCase().replaceAll(" ", "");

Tag? tryParseTagFromName(String name) {
  final simplifiedName = simplifyTagName(name);

  return Tag.values
          .where(
            (tag) => simplifyTagName(tag.tagID) == simplifiedName,
          )
          .firstOrNull ??
      parseOldVersion(simplifiedName);
}
