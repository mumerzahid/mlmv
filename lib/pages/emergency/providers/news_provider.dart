import 'dart:async';
import 'package:dart_rss/dart_rss.dart';
import 'package:http/http.dart' as http;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/news_item.dart';

final newsProvider = AsyncNotifierProvider<NewsNotifier, List<NewsItem>>(() {
  return NewsNotifier();
});

class NewsNotifier extends AsyncNotifier<List<NewsItem>> {
  static const String rssUrl =
      'https://news.google.com/rss/search?q=emergency+OR+disaster+OR+safety+site:rnz.co.nz+OR+site:stuff.co.nz+location:New+Zealand&hl=en-NZ&gl=NZ&ceid=NZ:en';

  @override
  FutureOr<List<NewsItem>> build() async {
    return _fetchNews();
  }

  Future<void> refreshNews() async {
    // Refresh guard: If already loading, ignore request to prevent duplicates
    if (state.isLoading) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchNews());
  }

  Future<List<NewsItem>> _fetchNews() async {
    final response = await http.get(Uri.parse(rssUrl));

    if (response.statusCode != 200) {
      throw Exception('Failed to load news feed');
    }

    final feed = RssFeed.parse(response.body);
    
    return feed.items.map((item) {
      // Extract source from title or use default
      // Google News titles often end with " - Source"
      final parts = item.title?.split(' - ') ?? [];
      final source = parts.length > 1 ? parts.last : 'NZ News';
      final cleanTitle = parts.length > 1 ? parts.sublist(0, parts.length - 1).join(' - ') : (item.title ?? '');

      return NewsItem(
        title: cleanTitle,
        description: item.description,
        link: item.link ?? '',
        pubDate: _parseDate(item.pubDate),
        source: source,
      );
    }).toList();
  }

  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null) return null;
    try {
      // Rss dates are typically RFC822
      return DateTime.parse(dateStr);
    } catch (_) {
      // Fallback or custom parsing if needed
      return null;
    }
  }
}
