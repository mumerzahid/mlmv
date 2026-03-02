import 'package:extended_wrap/extended_wrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/util/compare_bool.dart';
import 'package:peer_support_mlmv/widgets/ExpandableWrap.dart';

class DiscoverFiltersTagsExpandable extends ConsumerWidget {
  const DiscoverFiltersTagsExpandable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var selectedTags = ref
        .watch(discoverFilterProvider.select((value) => value.selected_tags));
    var tags = Tag.values;

    return Column(
      children: [
        Expandable(
          buildChild: (expanded, setExpanded) {
            List<Tag> sortedData = tags;

            if (!expanded) {
              sortedData = (sortedData
                      .map((tag) => (tag, selectedTags.contains(tag)))
                      .toList()
                    ..sort((a, b) => b.$2.compareTo(a.$2)))
                  .map((v) => v.$1)
                  .toList();
            }

            final children = sortedData
                .map(
                  (tag) => FilterChip(
                    key: ObjectKey(tag.getLabel(context.l10n)),
                    onSelected: (value) {
                      ref.read(discoverFilterProvider.notifier).toggleTag(tag);
                    },
                    selected: selectedTags.contains(tag),
                    label: Text(
                      tag.getLabel(context.l10n),
                    ),
                  ),
                )
                .toList();

            return ExtendedWrap(
              overflowWidget: !expanded
                  ? ExcludeSemantics(
                      child: FilterChip(
                        label: const Text('...'),
                        onSelected: (_) {
                          setExpanded(true);
                        },
                      ),
                    )
                  : null,
              runAlignment: WrapAlignment.center,
              runSpacing: 8,
              spacing: 12,
              maxLines: expanded ? 20 : 1,
              alignment: WrapAlignment.center,
              children: children,
            );
          },
        ),
      ],
    );
  }
}
