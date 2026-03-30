import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/IconFilterChip.dart';

class TagsCategorised extends ConsumerWidget {
  final TagCategory category;
  // Optional callback for external tag management
  final void Function(List<Tag>)? onTagsChanged;
  // Optional list of externally managed tags
  final List<Tag>? selectedTags;

  const TagsCategorised({
    required this.category,
    this.onTagsChanged,
    this.selectedTags,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If we're managing tags externally, use those. Otherwise use the filter provider
    final isExternallyManaged = onTagsChanged != null && selectedTags != null;

    final hasSelectedTags = isExternallyManaged
        ? selectedTags!.any((tag) => category.tags.contains(tag))
        : ref.watch(
            discoverFilterProvider
                .select((value) => value.hasSelectedTagsInCategory(category)),
          );

    showTagsDialog() => showDialog<void>(
          context: context,
          builder: (_) => TagSelectionDialog(
            category: category,
            onTagsChanged: onTagsChanged,
            selectedTags: selectedTags,
          ),
        );

    return ButtonSemantics(
      label: "${category.getLabel(context.l10n)} Tags",
      action: "Show ${category.getLabel(context.l10n)} Tags dialog",
      onTap: showTagsDialog,
      child: IconFilterChip(
        icon: Icon(category.icon),
        label: Text(
          category.getLabel(context.l10n),
          style: context.largeLabelStyle,
        ),
        selected: hasSelectedTags,
        onSelected: (selected) => showTagsDialog(),
      ),
    );
  }
}

class TagSelectionDialog extends HookConsumerWidget {
  final TagCategory category;
  final void Function(List<Tag>)? onTagsChanged;
  final List<Tag>? selectedTags;

  const TagSelectionDialog({
    required this.category,
    this.onTagsChanged,
    this.selectedTags,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExternallyManaged = onTagsChanged != null && selectedTags != null;

    // Create local state initialized from either source
    final localTags = useState<List<Tag>>(
      isExternallyManaged
          ? List<Tag>.from(selectedTags!)
          : ref.read(discoverFilterProvider).selected_tags,
    );

    return Dialog(
      surfaceTintColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 512),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Text(
                      context.l10n.profile_tags,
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
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: AppTheme.pagePadding,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: category.tags
                        .map(
                          (tag) => _FilterTagItem(
                            tag: tag,
                            selected: localTags.value.contains(tag),
                            onToggle: () {
                              final newTags = List<Tag>.from(localTags.value);
                              if (localTags.value.contains(tag)) {
                                newTags.remove(tag);
                              } else {
                                newTags.add(tag);
                              }
                              localTags.value = newTags;

                              if (isExternallyManaged) {
                                onTagsChanged!(newTags);
                              } else {
                                ref
                                    .read(discoverFilterProvider.notifier)
                                    .toggleTag(tag);
                              }
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.l10n.ok),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTagItem extends StatelessWidget {
  const _FilterTagItem({
    required this.tag,
    required this.selected,
    required this.onToggle,
  });

  final Tag tag;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return ButtonSemantics(
      label: "${tag.getLabel(context.l10n)} Tag",
      selected: selected,
      onTap: onToggle,
      child: FilterChip(
        selected: selected,
        onSelected: (_) => onToggle(),
        label: Text(
          tag.getLabel(context.l10n),
          style: context.largeLabelStyle,
        ),
      ),
    );
  }
}
