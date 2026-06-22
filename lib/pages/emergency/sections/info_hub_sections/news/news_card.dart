import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/pages/emergency/model/news_item.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/info_hub_sections/news/source_badge.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';
import 'package:url_launcher/url_launcher.dart';

class NewsCard extends StatelessWidget {
  final NewsItem item;

  const NewsCard({super.key, required this.item});

  Future<void> _launchNewsUrl() async {
    final uri = Uri.parse(item.link);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch ${item.link}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CommonCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SourceBadge(source: item.source),
              if (item.pubDate != null)
                Text(
                  _formatDate(item.pubDate!),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _launchNewsUrl,
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Read Article'),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44), // WCAG minimum hit size
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}