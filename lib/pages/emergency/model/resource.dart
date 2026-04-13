enum ResourceCategory {
  all,
  planningGuides,
  officialAlerts,
  newsUpdates,
  disabilitySupport,
  communitySupport,
}

class Resource {
  final String title;
  final String description;
  final String url;
  final ResourceCategory category;

  const Resource({
    required this.title,
    required this.description,
    required this.url,
    required this.category,
  });
}
