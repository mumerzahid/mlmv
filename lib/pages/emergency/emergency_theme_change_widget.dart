import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/state/themeMode.dart';
import 'package:peer_support_mlmv/util/images.dart';
import 'package:peer_support_mlmv/util/theme.dart';

class EmergencyThemeChangeWidget extends HookConsumerWidget {
  const EmergencyThemeChangeWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final themeSetting = ref.watch(themeProvider).value;

    return Container(
      decoration: BoxDecoration(
        color:
            isDarkMode ? AppTheme.textScalerBgDark : AppTheme.textScalerBgLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        onPressed: () {
          final newSetting = switch (themeSetting) {
            ThemeSetting.dark => ThemeSetting.light,
            ThemeSetting.light => ThemeSetting.dark,
            _ => isDarkMode ? ThemeSetting.light : ThemeSetting.dark,
          };
          ref.read(themeProvider.notifier).setThemeMode(newSetting);
        },
        tooltip: isDarkMode ? context.l10n.change_to_light_mode : context.l10n.change_to_dark_mode,
        icon: SvgPicture.asset(
          isDarkMode ? AppImages.sunIcon : AppImages.moonIcon,
          semanticsLabel:
              isDarkMode ? context.l10n.change_to_light_mode : context.l10n.change_to_dark_mode,
        ),
      ),
    );
  }
}
