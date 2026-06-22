import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/model/news_item.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/news_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/info_hub_sections/news/news_card.dart';
import 'package:peer_support_mlmv/widgets/common_elevated_button.dart';

class NewsView extends ConsumerWidget {
  const NewsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(newsProvider);
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  context.l10n.emergency_sub_tab_news,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Semantics(
                label: context.l10n.emergency_news_refresh_button,
                button: true,
                child: CommonElevatedButton(
                  onPressed: () =>
                      ref.read(newsProvider.notifier).refreshNews(),
                  label: newsAsync.isLoading
                      ? context.l10n.emergency_news_refresh_busy
                      : context.l10n.emergency_news_refresh_button,
                  isLoading: newsAsync.isLoading,
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: theme.colorScheme.onSecondary,
                  borderRadius: 32,
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: newsAsync.when(
            data: (news) => _NewsList(news: news),
            error: (err, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load safety news.\n$err',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      ],
    );
  }
}

class _NewsList extends StatelessWidget {
  final List<NewsItem> news;

  const _NewsList({required this.news});

  @override
  Widget build(BuildContext context) {
    if (news.isEmpty) {
      return Center(
        child: Text(context.l10n.emergency_news_empty),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: news.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => NewsCard(item: news[index]),
    );
  }
}
