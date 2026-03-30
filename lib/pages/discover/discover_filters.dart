import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/pages/discover/filter_tags_categorised.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/pages/discover/location_filter.dart';
import 'package:peer_support_mlmv/pages/discover/search_filter_widget.dart';

import 'package:peer_support_mlmv/widgets/IconFilterChip.dart';
import 'package:url_launcher/url_launcher.dart';

class DiscoverFiltersWidget extends ConsumerWidget {
  const DiscoverFiltersWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterNotifier = ref.watch(discoverFilterProvider.notifier);
    final controller = filterNotifier.controller;

    return ContainerSemantics(
      label: context.l10n.filters,
      child: Container(
        padding: AppTheme.pagePadding,
        child: Column(
          children: [
            SizedBox(
              width: 512,
              child: Row(
                children: [
                  Expanded(
                    child: SearchFilterWidget(
                      controller: controller,
                      // autofocus: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ExcludeSemantics(
              child: Text(
                context.l10n.filters,
                style: context.headlineStyle,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 16, // Adjust the vertical spacing between runs here
              children: [
                // const _VerifiedOnlyButton(),
                const LocationFilter(),
                // Place the filter chips here
                for (var category
                    in (TagCategory.values.toList()
                      ..sort((a, b) => a.compareTo(b))))
                  TagsCategorised(category: category),
                // This SizedBox acts as a line break for the Wrap widget
                const SizedBox(
                  width: double.infinity, // forces a wrap to the next line
                  height: 0, // no height to avoid extra space
                ),
              ],
            ),
            // CancelFilters button is now outside the Wrap widget to be on its own line
            Container(
              // Align the button to the left
              // Add padding to adjust the button's position
              padding: const EdgeInsets.only(
                top: 16.0,
              ), // Adjust the top and bottom padding here
              child: const Tooltip(
                message: 'Clear search and filters',
                child: CancelFilters(), // Only the button is wrapped
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final trainingUrl =
    Uri.parse("https://mylifemyvoice.org.nz/peer-support-training");

class _VerifiedOnlyButton extends ConsumerWidget {
  const _VerifiedOnlyButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      discoverFilterProvider.select((value) => value.verified_only),
    );

    void setIsVerifiedSelected(bool selected) {
      ref.read(discoverFilterProvider.notifier).setVerifiedOnly(selected);
    }

    return ButtonSemantics(
      label: context.l10n.verified_only,
      action: selected
          ? context.l10n.unverified_allow
          : context.l10n.verified_filter,
      selected: selected,
      onTap: () {
        setIsVerifiedSelected(!selected);
      },
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          IconFilterChip(
            onSelected: setIsVerifiedSelected,
            selected: selected,
            icon: const Icon(AppTheme.qualification_icon),
            label: Text(
              "${context.l10n.verified_only}    ",
              style: context.largeLabelStyle,
            ),
          ),
          Positioned(
            right: 9,
            child: Tooltip(
              message:
                  "Verified users have gone through training and vetting. To learn more, click here or go to ${trainingUrl.host}${trainingUrl.path}",
              child: InkWell(
                onTap: () {
                  launchUrl(trainingUrl);
                },
                child: const Opacity(
                  opacity: 0.5,
                  child: Icon(Icons.info_outline, size: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CancelFilters extends ConsumerWidget {
  const CancelFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(discoverFilterProvider);

    if (filters.isDefault) {
      return const SizedBox.shrink();
    } else {
      return ButtonSemantics(
        label: context.l10n.clear_filters,
        action: context.l10n.clear_filters,
        onTap: ref.read(discoverFilterProvider.notifier).resetFilters,
        child: ElevatedButton(
          onPressed: ref.read(discoverFilterProvider.notifier).resetFilters,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 4.0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.filter_alt_off,
                ),
                const SizedBox(
                  width: 4,
                ),
                Text(
                  'Clear filters',
                  style: context.largeLabelStyle,
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}
