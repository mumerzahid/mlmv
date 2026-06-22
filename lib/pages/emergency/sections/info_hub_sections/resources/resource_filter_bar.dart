import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/model/resource.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/resource_provider.dart';

class ResourceFilterBar extends ConsumerWidget {
  const ResourceFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedResourceCategoryProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: ResourceCategory.values.map((category) {
          final isSelected = selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(_getCategoryLabel(category, context)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  ref.read(selectedResourceCategoryProvider.notifier).state = category;
                }
              },
              selectedColor: _getCategoryColor(category, context).withOpacity(0.2),
              labelStyle: TextStyle(
                color: isSelected ? _getCategoryColor(category, context) : null,
                fontWeight: isSelected ? FontWeight.bold : null,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _getCategoryLabel(ResourceCategory category, BuildContext context) {
    return switch (category) {
      ResourceCategory.all => context.l10n.emergency_resource_category_all,
      ResourceCategory.planningGuides => context.l10n.emergency_resource_category_planning,
      ResourceCategory.officialAlerts => context.l10n.emergency_resource_category_alerts,
      ResourceCategory.newsUpdates => context.l10n.emergency_resource_category_news,
      ResourceCategory.disabilitySupport => context.l10n.emergency_resource_category_disability,
      ResourceCategory.communitySupport => context.l10n.emergency_resource_category_community,
    };
  }

  Color _getCategoryColor(ResourceCategory category, BuildContext context) {
    final theme = Theme.of(context);
    return switch (category) {
      ResourceCategory.all => theme.colorScheme.primary,
      ResourceCategory.planningGuides => Colors.teal,
      ResourceCategory.officialAlerts => Colors.orange,
      ResourceCategory.newsUpdates => Colors.blue,
      ResourceCategory.disabilitySupport => Colors.purple,
      ResourceCategory.communitySupport => Colors.redAccent,
    };
  }
}
