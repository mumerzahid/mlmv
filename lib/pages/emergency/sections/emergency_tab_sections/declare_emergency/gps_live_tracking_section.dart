import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/location_provider.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';
import 'package:peer_support_mlmv/widgets/common_switch.dart';

class GpsLiveTrackingSection extends HookConsumerWidget {
  const GpsLiveTrackingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackingState = ref.watch(locationTrackingProvider);
    final trackingNotifier = ref.read(locationTrackingProvider.notifier);

    final durations = ["1m", "5m", "10m", "1h", "4h"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "GPS Live Tracking",
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (trackingState.isTracking && trackingState.lastPosition != null) ...[
                  Text(
                    "Accuracy: ${trackingState.lastPosition!.accuracy.toStringAsFixed(1)}m",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.green),
                  ),
                  Text(
                    "Lat: ${trackingState.lastPosition!.latitude.toStringAsFixed(5)}, Long: ${trackingState.lastPosition!.longitude.toStringAsFixed(5)}",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
            CommonSwitch(
              value: trackingState.isTracking,
              activeColor: AppTheme.emergencyPlanColor,
              onChanged: (val) {
                if (val) {
                  trackingNotifier.startTracking();
                } else {
                  trackingNotifier.stopTracking();
                }
              },
            ),
          ],
        ),
        if (trackingState.errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              trackingState.errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        if (trackingState.isTracking) ...[
          const SizedBox(height: 16),
          CommonCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: durations.map((duration) {
                final isSelected = trackingState.selectedDuration == duration;
                return InkWell(
                  onTap: () {
                    trackingNotifier.setDuration(duration);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.emergencyPlanColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      duration,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected
                            ? Colors.black
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          if (trackingState.trackingEndTime != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 4),
              child: Text(
                "Tracking will automatically stop at ${trackingState.trackingEndTime!.hour}:${trackingState.trackingEndTime!.minute.toString().padLeft(2, '0')}",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ],
    );
  }
}
