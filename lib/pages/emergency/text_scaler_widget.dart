import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/state/emergencyFontScale.dart';
import 'package:peer_support_mlmv/util/images.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class TextScalerWidget extends HookConsumerWidget {
  const TextScalerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final scalePoints = ref.watch(emergencyFontScaleProvider);
    final color = theme.colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 11),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.textScalerBgDark : AppTheme.textScalerBgLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: scalePoints > -1
                ? () => ref.read(emergencyFontScaleProvider.notifier).state--
                : null,
            icon: SvgPicture.asset(
              AppImages.minimizeIcon,
              semanticsLabel: 'Decrease font size',
              colorFilter: ColorFilter.mode(
                scalePoints > -1 ? color : color.withValues(alpha: 0.3),
                BlendMode.srcIn,
              ),
              width: 16,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Decrease font size',
          ),
          const SizedBox(width: 12),
          Text(
            "A",
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: scalePoints < 2
                ? () => ref.read(emergencyFontScaleProvider.notifier).state++
                : null,
            icon: SvgPicture.asset(
              AppImages.increaseIcon,
              semanticsLabel: 'Increase font size',
              colorFilter: ColorFilter.mode(
                scalePoints < 2 ? color : color.withValues(alpha: 0.3),
                BlendMode.srcIn,
              ),
              width: 16,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Increase font size',
          ),
        ],
      ),
    );
  }
}
