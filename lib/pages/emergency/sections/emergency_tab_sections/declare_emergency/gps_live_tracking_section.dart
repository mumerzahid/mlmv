import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:peer_support_mlmv/widgets/common_card.dart';
import 'package:peer_support_mlmv/widgets/common_switch.dart';

class GpsLiveTrackingSection extends HookConsumerWidget {
  const GpsLiveTrackingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTrackingLive = useState<bool>(false);
    final trackingDuration = useState<String>('1m');

    final durations = ["1m", "5m", "10m", "1h", "4h"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "GPS Live Tracking",
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            CommonSwitch(
              value: isTrackingLive.value,
              activeColor: AppTheme.emergencyPlanColor,
              onChanged: (val) {
                isTrackingLive.value = val;
                if (val) {
                  debugPrint("tracking live location for ${trackingDuration.value} much time.");
                }
              },
            ),
          ],
        ),
        if (isTrackingLive.value) ...[
          const SizedBox(height: 16),
          CommonCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: durations.map((duration) {
                final isSelected = trackingDuration.value == duration;
                return InkWell(
                  onTap: () {
                    trackingDuration.value = duration;
                    debugPrint("tracking live location for $duration much time.");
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
        ],
      ],
    );
  }
}
