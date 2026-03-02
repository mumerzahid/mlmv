import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/IconFilterChip.dart';

class DiscoverFiltersTagsMinimised extends ConsumerWidget {
  const DiscoverFiltersTagsMinimised({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var selectedTags = ref
        .watch(discoverFilterProvider.select((value) => value.selected_tags));

    showDiscoverTagsDialog() => showDialog<void>(
          context: context,
          builder: (_) => const DiscoverFilterTagsDialog(),
        );

    return ButtonSemantics(
      label: "Filter Tags",
      action: "Show tags dialog",
      onTap: showDiscoverTagsDialog,
      child: IconFilterChip(
        icon: const Icon(Icons.tag),
        label: const Text("Tags"),
        selected: selectedTags.isNotEmpty,
        onSelected: (selected) => {showDiscoverTagsDialog()},
      ),
    );
  }
}

class DiscoverFilterTagsDialog extends ConsumerWidget {
  const DiscoverFilterTagsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var selectedTags = ref
        .watch(discoverFilterProvider.select((value) => value.selected_tags));

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24.0), // Mimic SimpleDialog's padding
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header styled similar to SimpleDialog's title
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Text(
                      "Tags",
                      style: context.headlineStyle,
                    ),
                  ),
                  const Spacer(),
                  CloseButton(
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Scrollable tags
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: AppTheme.pagePadding,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: Tag.values
                        .map(
                          (tag) => _FilterTagItem(
                            tag: tag,
                            selected: selectedTags.contains(tag),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
            // Space above the footer
            const SizedBox(height: 20.0),
            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Apply"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTagItem extends ConsumerWidget {
  const _FilterTagItem({required this.tag, required this.selected});

  final Tag tag;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void toggleTag() {
      ref.read(discoverFilterProvider.notifier).toggleTag(tag);
    }

    return ButtonSemantics(
      label: "${tag.getLabel(context.l10n)} Tag",
      selected: selected,
      onTap: toggleTag,
      child: FilterChip(
        selected: selected,
        onSelected: (selected) {
          toggleTag();
        },
        label: Text(
          tag.getLabel(context.l10n),
          style: context.largeLabelStyle,
        ),
      ),
    );
  }
}
