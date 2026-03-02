import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:peer_support_mlmv/util/semantics.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/CustomPopupMenuItem.dart';
import 'package:peer_support_mlmv/widgets/IconFilterChip.dart';
import 'package:peer_support_mlmv/widgets/location/RegionItem.dart';

const itemPadding = EdgeInsets.only(left: 16);

class LocationSelectorButton extends HookConsumerWidget {
  const LocationSelectorButton({
    super.key,
    this.currentLocation,
    required this.label,
    required this.onLocationChanged,
  });

  final Location? currentLocation;
  final String label;
  final void Function(Location?) onLocationChanged;

  @override
  Widget build(BuildContext oldContext, WidgetRef ref) {
    final expandedRegions = useState<Map<Region, bool>>({});

    final overrideTheme = oldContext.theme.copyWith(
      listTileTheme: oldContext.theme.listTileTheme
          .copyWith(contentPadding: itemPadding, minVerticalPadding: 0.0),
      popupMenuTheme: oldContext.theme.popupMenuTheme.copyWith(),
    );

    //use an optional type as a raw null will be ignored by flutter and treated as a pop of the menu
    return Theme(
      data: overrideTheme,
      child: Builder(
        builder: (context) => ButtonSemantics(
          label: currentLocation
                  ?.getLabel(context.l10n)
                  .call((p0) => "$p0 selected") ??
              label,
          onTap: () {
            _showPopupMenu(context, expandedRegions);
          },
          action: context.l10n.location_select,
          child: IconFilterChip(
            selected: currentLocation != null,
            icon: const Icon(AppTheme.location_icon),
            label: Text(
              currentLocation?.getLabel(context.l10n) ?? label,
              style: context.largeLabelStyle,
            ),
            onSelected: (selected) {
              _showPopupMenu(context, expandedRegions);
            },
          ),
        ),
      ),
    );
  }

  List<PopupMenuItem<Option<Location>>> _buildLocationItems(
    BuildContext context,
    List<Region> sortedRegions,
    ValueNotifier<Map<Region, bool>> expandedRegions,
  ) {
    final items = <PopupMenuItem<Option<Location>>>[
      PopupMenuItem<Option<Location>>(
        // padding: tilePadding,
        padding: itemPadding,
        value: const None(),
        child: Text(
          context.l10n.none,
          style: context.labelStyle,
        ),
      ),
    ];

    for (var region in sortedRegions) {
      items.add(
        CustomPopupMenuItem<Option<Location>>(
          child: RegionItem(
            region: region,
            onLocationChanged: onLocationChanged,
            onRegionExpanded: (region, expanded) {
              expandedRegions.value = {
                ...expandedRegions.value,
                region: expanded,
              };
            },
            isExpanded: expandedRegions.value[region],
          ),
        ),
      );
    }

    return items;
  }

  void _showPopupMenu(
    BuildContext context,
    ValueNotifier<Map<Region, bool>> expandedRegions,
  ) {
    List<Region> sortedRegions = Region.values.toList()..sort();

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

    showMenu<Option<Location>>(
      context: context,
      position: position,
      items: _buildLocationItems(context, sortedRegions, expandedRegions),
    ).then((Option<Location>? selectedOption) {
      if (selectedOption != null) {
        onLocationChanged(selectedOption.toNullable());
      }
    });
  }
}
