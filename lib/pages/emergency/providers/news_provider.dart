import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:dart_rss/dart_rss.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/news_item.dart';

final newsProvider = AsyncNotifierProvider<NewsNotifier, List<NewsItem>>(() {
  return NewsNotifier();
});

class NewsNotifier extends AsyncNotifier<List<NewsItem>> {
  static final String rssUrl = kIsWeb
      ? 'https://api.mucanto.com/api/v1/safety-news'
      : 'https://news.google.com/rss/search?q=emergency+OR+disaster+OR+safety+site:rnz.co.nz+OR+site:stuff.co.nz+location:New+Zealand&hl=en-NZ&gl=NZ&ceid=NZ:en';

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
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      // 1. Try standard ISO 8601
      return DateTime.parse(dateStr);
    } catch (_) {
      try {
        // 2. Try RFC 822 / RSS format (e.g. "Mon, 13 Apr 2026 10:00:00 GMT")
        // DateFormat doesn't handle named timezones well, so we strip them if numeric offset isn't present
        final cleanDateStr = dateStr.replaceFirst(RegExp(r' [A-Z]{3,4}$'), '');
        final format = DateFormat('E, d MMM yyyy HH:mm:ss');
        return format.parse(cleanDateStr, true);
      } catch (e) {
        // Log error silently and return null to hide date instead of crashing
        return null;
      }
    }
  }
}
