import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/ExpandableButton.dart';
import 'package:peer_support_mlmv/widgets/location/LocationSelectorButton.dart';

class RegionItem extends StatelessWidget {
  final Region region;
  final void Function(Location?) onLocationChanged;
  final void Function(Region, bool) onRegionExpanded;
  final bool? isExpanded;

  const RegionItem({
    super.key,
    required this.region,
    required this.onLocationChanged,
    required this.onRegionExpanded,
    this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    List<City> sortedCities = region.cities..sort();
    return ExpandableButton(
      semanticLabel: region.name,
      // innerPadding: itemPadding,
      initialExpansion: isExpanded,
      onExpansionChanged: (isExpanded) => onRegionExpanded(region, isExpanded),
      expandedChild: (region).cities.isNotEmpty
          ? Column(
              children: sortedCities
                  .map(
                    (city) => Semantics(
                      button: true,
                      child: ListTile(
                        title: Padding(
                          padding: itemPadding,
                          child: Text(
                            city.getLabel(context.l10n),
                            style: context.labelStyle,
                          ),
                        ),
                        onTap: () {
                          onLocationChanged(city);
                          context.pop();
                        },
                      ),
                    ),
                  )
                  .toList(),
            )
          : null, // Do not pass an empty Column, pass null instead. This is to ensure that unpopulated regions don't display with an arrow
      onButtonTap: () {
        onLocationChanged(region);
        context.pop(); // Close the popup when a region is selected
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: itemPadding,
          child: Text(
            region.getLabel(context.l10n),
            style: context.labelStyle,
            // textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
