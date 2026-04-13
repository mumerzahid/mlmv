import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/model/resource.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';
import 'package:url_launcher/url_launcher.dart';

class ResourceCard extends StatelessWidget {
  final Resource resource;

  const ResourceCard({
    super.key,
    required this.resource,
  });

  Future<void> _launchUrl() async {
    final uri = Uri.parse(resource.url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch ${resource.url}');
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  resource.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _CategoryBadge(category: resource.category),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            resource.description,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _launchUrl,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.emergency_resource_view_button,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.open_in_new,
                    size: 14,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final ResourceCategory category;

  const _CategoryBadge({required this.category});

  String _getCategoryName(BuildContext context) {
    return switch (category) {
      ResourceCategory.all => context.l10n.emergency_resource_category_all,
      ResourceCategory.planningGuides => context.l10n.emergency_resource_category_planning,
      ResourceCategory.officialAlerts => context.l10n.emergency_resource_category_alerts,
      ResourceCategory.newsUpdates => context.l10n.emergency_resource_category_news,
      ResourceCategory.disabilitySupport => context.l10n.emergency_resource_category_disability,
      ResourceCategory.communitySupport => context.l10n.emergency_resource_category_community,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getCategoryName(context),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
