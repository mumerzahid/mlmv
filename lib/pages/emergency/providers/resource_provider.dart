import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/resource.dart';

final selectedResourceCategoryProvider = StateProvider<ResourceCategory>((ref) => ResourceCategory.all);

final resourcesProvider = Provider<List<Resource>>((ref) {
  return [
    const Resource(
      title: 'WREMO – Preparing for an Emergency (Disabled People Guide)',
      description: 'A guide developed by and for disabled people. Includes person-centered emergency planning and accessible formats.',
      url: 'https://www.wremo.nz/',
      category: ResourceCategory.planningGuides,
    ),
    const Resource(
      title: 'Get Ready (Civil Defence)',
      description: 'National guidance on preparing for earthquakes, floods, storms, tsunami and other emergencies.',
      url: 'https://getready.govt.nz',
      category: ResourceCategory.planningGuides,
    ),
    const Resource(
      title: 'Get Ready – Alternate Formats',
      description: 'Emergency preparedness materials in Easy Read, NZSL, audio, Braille, and large print formats.',
      url: 'https://getready.govt.nz/alternate-formats',
      category: ResourceCategory.planningGuides,
    ),
    const Resource(
      title: 'National Emergency Management Agency (Civil Defence)',
      description: 'Official national emergency management agency with alerts and preparedness guidance.',
      url: 'https://www.civildefence.govt.nz',
      category: ResourceCategory.officialAlerts,
    ),
    const Resource(
      title: 'Emergency Mobile Alerts (NZ)',
      description: 'Information about government emergency alerts sent directly to mobile phones.',
      url: 'https://www.civildefence.govt.nz/strategy-capability/alerts-warnings',
      category: ResourceCategory.officialAlerts,
    ),
    const Resource(
      title: 'RNZ (Radio New Zealand)',
      description: 'Up-to-date national emergency news coverage and live radio updates.',
      url: 'https://www.rnz.co.nz',
      category: ResourceCategory.newsUpdates,
    ),
    const Resource(
      title: 'Stuff NZ',
      description: 'National and regional emergency and weather coverage.',
      url: 'https://www.stuff.co.nz',
      category: ResourceCategory.newsUpdates,
    ),
    const Resource(
      title: 'Whaikaha – Ministry of Disabled People',
      description: 'Government ministry focused on disability policy and support services.',
      url: 'https://www.whaikaha.govt.nz',
      category: ResourceCategory.disabilitySupport,
    ),
    const Resource(
      title: 'Disability Support Services – Emergency Preparation',
      description: 'Information on emergency planning and disability-related support services.',
      url: 'https://www.disabilitysupport.govt.nz/disabled-people/support-and-services/emergency-preparation-and-support',
      category: ResourceCategory.disabilitySupport,
    ),
    const Resource(
      title: 'Firstport NZ – In an Emergency',
      description: 'Guidance on emergency services, disability supports, and wellbeing resources.',
      url: 'https://firstport.co.nz/get-support/wellbeing/tinana/in-an-emergency',
      category: ResourceCategory.disabilitySupport,
    ),
    const Resource(
      title: 'Emergency Services – Call 111',
      description: 'Call 111 for Police, Fire, or Ambulance in life-threatening emergencies. Text 111 available for registered users.',
      url: 'https://www.police.govt.nz/advice-services/emergencies-and-safety/what-do-if-emergency',
      category: ResourceCategory.communitySupport,
    ),
    const Resource(
      title: 'New Zealand Red Cross – Get Good & Ready',
      description: 'Practical emergency preparedness advice and community response information.',
      url: 'https://www.redcross.org.nz/get-help/emergencies-and-disasters/prepare-for-a-disaster-get-good-and-ready',
      category: ResourceCategory.communitySupport,
    ),
  ];
});

final filteredResourcesProvider = Provider<List<Resource>>((ref) {
  final category = ref.watch(selectedResourceCategoryProvider);
  final allResources = ref.watch(resourcesProvider);

  if (category == ResourceCategory.all) {
    return allResources;
  }

  return allResources.where((r) => r.category == category).toList();
});
