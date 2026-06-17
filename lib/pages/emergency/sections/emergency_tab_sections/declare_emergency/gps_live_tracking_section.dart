import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/location_provider.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';
import 'package:peer_support_mlmv/widgets/common_switch.dart';

class GpsLiveTrackingSection extends ConsumerWidget {
  const GpsLiveTrackingSection({super.key});

  static const _durations = ['1m', '5m', '10m', '1h', '4h'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTracking = ref.watch(
      locationTrackingProvider.select((s) => s.isTracking),
    );
    final errorMessage = ref.watch(
      locationTrackingProvider.select((s) => s.errorMessage),
    );
    final trackingEndTime = ref.watch(
      locationTrackingProvider.select((s) => s.trackingEndTime),
    );
    final selectedDuration = ref.watch(
      locationTrackingProvider.select((s) => s.selectedDuration),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(child: _GpsTrackingInfo()),
            const SizedBox(width: 12),
            const _GpsTrackingToggle(),
          ],
        ),
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              errorMessage,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        if (isTracking) ...[
          const SizedBox(height: 16),
          CommonCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _durations.map((duration) {
                  final isSelected = selectedDuration == duration;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => ref
                          .read(locationTrackingProvider.notifier)
                          .setDuration(duration),
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.emergencyPlanColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          duration,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.black
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (trackingEndTime != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 4),
              child: Text(
                'Tracking will automatically stop at ${trackingEndTime.hour}:${trackingEndTime.minute.toString().padLeft(2, '0')}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ],
    );
  }
}

/// Isolated from position stream updates so the switch is not rebuilt every
/// few seconds while tracking (which caused missed taps on web).
class _GpsTrackingToggle extends ConsumerWidget {
  const _GpsTrackingToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTracking = ref.watch(
      locationTrackingProvider.select((s) => s.isTracking),
    );
    final notifier = ref.read(locationTrackingProvider.notifier);

    return CommonSwitch(
      value: isTracking,
      activeColor: AppTheme.emergencyPlanColor,
      onChanged: (val) {
        if (val) {
          notifier.startTracking();
        } else {
          notifier.stopTracking();
        }
      },
    );
  }
}

class _GpsTrackingInfo extends ConsumerWidget {
  const _GpsTrackingInfo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTracking = ref.watch(
      locationTrackingProvider.select((s) => s.isTracking),
    );
    final lastPosition = ref.watch(
      locationTrackingProvider.select((s) => s.lastPosition),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GPS Live Tracking',
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (isTracking && lastPosition != null) ...[
          Text(
            'Accuracy: ${lastPosition.accuracy.toStringAsFixed(1)}m',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.green),
          ),
          Text(
            'Lat: ${lastPosition.latitude.toStringAsFixed(5)}, Long: ${lastPosition.longitude.toStringAsFixed(5)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
