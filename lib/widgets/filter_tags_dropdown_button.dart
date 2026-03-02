import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/model/Tag.dart';
import 'package:peer_support_mlmv/pages/discover/filter_tags_categorised.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/CustomPopupMenuItem.dart';
import 'package:peer_support_mlmv/widgets/IconFilterChip.dart';

const itemPadding = EdgeInsets.only(left: 16);
const filter_tags_action = "Select tags";
const filter_tags_label = "Filter tags";

class FilterTagsDropdownButton extends HookConsumerWidget {
  const FilterTagsDropdownButton({
    super.key,
  });

  @override
  Widget build(BuildContext oldContext, WidgetRef ref) {
    List<TagCategory> sortedCategories = TagCategory.values.toList()
      ..sort((a, b) => a.compareTo(b));

    // Using TagsCategorised without external management for filter behavior
    List<Widget> categoryWidgets = sortedCategories.map((category) {
      return TagsCategorised(category: category);
    }).toList();

    final isFilteringByTag = ref.watch(
      discoverFilterProvider.select((value) => value.selected_tags.isNotEmpty),
    );

    final overrideTheme = oldContext.theme.copyWith(
      listTileTheme: oldContext.theme.listTileTheme
          .copyWith(contentPadding: itemPadding, minVerticalPadding: 0.0),
      popupMenuTheme: oldContext.theme.popupMenuTheme.copyWith(),
    );

    return Theme(
      data: overrideTheme,
      child: Builder(
        builder: (context) {
          return ButtonSemantics(
            label: filter_tags_label,
            onTap: () {
              _showPopupMenu(context, categoryWidgets);
            },
            action: filter_tags_action,
            child: IconFilterChip(
              selected: isFilteringByTag,
              icon: const Icon(Icons.tag),
              label: Text(
                filter_tags_label,
                style: context.largeLabelStyle,
              ),
              onSelected: (selected) {
                _showPopupMenu(context, categoryWidgets);
              },
            ),
          );
        },
      ),
    );
  }

  List<CustomPopupMenuItem<Option<TagCategory>>> _buildCategoryItems(
    BuildContext context,
    List<Widget> categoryWidgets,
  ) {
    final items = <CustomPopupMenuItem<Option<TagCategory>>>[];

    for (var categoryWidget in categoryWidgets) {
      items.add(
        CustomPopupMenuItem<Option<TagCategory>>(
          child: Align(
            alignment: Alignment.centerLeft,
            child: categoryWidget,
          ),
        ),
      );
    }

    return items;
  }

  void _showPopupMenu(
    BuildContext context,
    List<Widget> categoryWidgets,
  ) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<Option<TagCategory>>(
      context: context,
      position: position,
      items: _buildCategoryItems(context, categoryWidgets),
    );
  }
}
