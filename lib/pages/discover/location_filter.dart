import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/state/filters.dart';
import 'package:peer_support_mlmv/widgets/location/LocationSelectorButton.dart';

class LocationFilter extends ConsumerWidget {
  const LocationFilter({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocation =
        ref.watch(discoverFilterProvider.select((value) => value.location));

    return LocationSelectorButton(
      currentLocation: currentLocation,
      onLocationChanged: (value) {
        ref.read(discoverFilterProvider.notifier).setLocation(value);
      },
      label: "Location",
    );
  }
}
