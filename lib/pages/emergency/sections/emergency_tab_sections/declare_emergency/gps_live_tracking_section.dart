import 'package:flutter/material.dart';
import 'package:peer_support_mlmv/pages/emergency/info_select_field.dart';

class GpsLiveTrackingSection extends StatelessWidget {
  const GpsLiveTrackingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "GPS Live Tracking",
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
