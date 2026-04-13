import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/resource_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/info_hub_sections/resources/resource_card.dart';
import 'package:peer_support_mlmv/pages/emergency/sections/info_hub_sections/resources/resource_filter_bar.dart';

class ResourceView extends ConsumerWidget {
  const ResourceView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resources = ref.watch(filteredResourcesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.library_books,
                color: Colors.blueGrey,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.emergency_resources_title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const Spacer(),
              Text(
                context.l10n.emergency_resources_nz_focus,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const ResourceFilterBar(),
          const SizedBox(height: 16),
          if (resources.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(context.l10n.emergency_resource_empty),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: resources.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return ResourceCard(resource: resources[index]);
              },
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
