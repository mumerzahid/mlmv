import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/model/tag.dart';
import 'package:peer_support_mlmv/pages/discover/filter_tags_categorised.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/CustomPopupMenuItem.dart';
import 'package:peer_support_mlmv/widgets/IconFilterChip.dart';

const itemPadding = EdgeInsets.only(left: 16);

class CategoryButton extends HookConsumerWidget {
  final List<TagCategory> selectedCategories;
  final List<Tag>? selectedTags;
  final void Function(List<Tag>)? onTagsChanged;

  const CategoryButton({
    required this.selectedCategories,
    required this.label,
    this.selectedTags,
    this.onTagsChanged,
    super.key,
  });

  final String label;

  @override
  Widget build(BuildContext oldContext, WidgetRef ref) {
    List<TagCategory> sortedCategories = TagCategory.values.toList()
      ..sort((a, b) => a.compareTo(b));

    // If we have external tag management, use it
    List<Widget> categoryWidgets = sortedCategories.map((category) {
      return TagsCategorised(
        category: category,
        selectedTags: selectedTags,
        onTagsChanged: onTagsChanged,
      );
    }).toList();

    final overrideTheme = oldContext.theme.copyWith(
      listTileTheme: oldContext.theme.listTileTheme
          .copyWith(contentPadding: itemPadding, minVerticalPadding: 0.0),
      popupMenuTheme: oldContext.theme.popupMenuTheme.copyWith(),
    );

    return Theme(
      data: overrideTheme,
      child: Builder(
        builder: (context) => ButtonSemantics(
          label: label,
          onTap: () {
            _showPopupMenu(context, categoryWidgets);
          },
          action: "Select tags",
          child: IconFilterChip(
            selected: selectedCategories.isNotEmpty,
            icon: const Icon(Icons.tag),
            label: Text(
              label,
              style: context.largeLabelStyle,
            ),
            onSelected: (selected) {
              _showPopupMenu(context, categoryWidgets);
            },
          ),
        ),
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
