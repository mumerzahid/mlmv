class NewsItem {
  final String title;
  final String? description;
  final String link;
  final DateTime? pubDate;
  final String source;

  const NewsItem({
    required this.title,
    this.description,
    required this.link,
    this.pubDate,
    this.source = 'Unknown',
  });
}
