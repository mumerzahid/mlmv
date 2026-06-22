import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/state/fontSizeMode.dart';
import 'package:peer_support_mlmv/state/themeMode.dart';
import 'package:peer_support_mlmv/state/highContrastMode.dart';
import 'package:peer_support_mlmv/util/images.dart';
import 'package:peer_support_mlmv/util/page_transitions.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class AppTheme {
  static const Color lightBlueBg = Color(0xFFEDF2F7);
  static const Color lighterBlueBg = Color(0xFFF7FBFF);
  static const Color darkBlueFg = Color(0xFF091B38);
  static const Color darkGreen = Color(0xFF50914A);
  static const Color darkRed = Color(0xFFF44336);
  static const Color lightRed = Color(0xFFFF6576);
  static const Color lightGreen = Color(0xFFA6DCA2);
  static Color outlineGrey = Colors.grey.shade400;
  static const Color offWhite = Color(0xFFE0E0E0);
  static const Color offWhiteBright = Color(0xFFEAEAEA);

  // greyscale
  // static const Color darkBlueGrey = Color(0xFF1E1E1E);
  // static const Color lightBlueGrey = Color(0xFF303030);

  // cool neutral
  static const Color darkBlueGrey = Color(0xFF202325);
  static const Color lightBlueGrey = Color(0xFF292D32);
  static const Color darkerGrey = Color(0xFF1A1A1A);
  static const Color darkGrey = Color(0xFF222222);
  static const Color grey = Color(0xFF272727);
  static const Color lightGrey = Color(0xFF2C2C2C);
  static const Color forumLineDark = Color(0xFF67696C);
  static const Color forumLineLight = Color(0xFFB2B2B2);
  static const Color buttonGrey = Colors.grey;
  static const Color newPostButtonDark = Color(0xFF33363a);

  static const Color emergencyPlanColor = Color(0xFF8CD0FD);
  static const Color emergencyEmergencyColor = Color(0xFFE63946);
  static const Color emergencyHistoryColor = Color(0xFF3B82F6);

  static const Color textScalerBgLight = Color(0xFFF0F4F8);
  static final Color textScalerBgDark =
      const Color(0xFF0F1724).withValues(alpha: 0.6);

  static const double pagePaddingH = 16;

  static const double bottomSpacing = 96;

  static const EdgeInsets pagePaddingScrollable = EdgeInsets.only(
    top: 16,
    bottom: 32,
    left: pagePaddingH * 2,
    right: pagePaddingH * 2,
  );

  static const Duration defaultAnimationDuration = Duration(milliseconds: 350);

  static const IconData location_icon = Icons.location_on;
  static const IconData qualification_icon = Icons.star_outline;
  // static const IconData

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pagePaddingH,
  );

  static const double maxContentWidth = 768;

  static const EdgeInsets verticalPadding = EdgeInsets.symmetric(vertical: 16);

  static ButtonStyle coloredElevatedButton(Color backgroundColor) =>
      ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor:
            ThemeData.estimateBrightnessForColor(backgroundColor) ==
                    Brightness.light
                ? Colors.black
                : Colors.white,
      );

  static ButtonStyle coloredOutlinedButton(Color backgroundColor) =>
      OutlinedButton.styleFrom(
        side: BorderSide(color: backgroundColor),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(8.0),
          ),
        ),
      );

  static ButtonStyle coloredIconButton(Color backgroundColor) =>
      ElevatedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.all(4),
        shape: const CircleBorder(),
        backgroundColor: backgroundColor,
        foregroundColor:
            ThemeData.estimateBrightnessForColor(backgroundColor) ==
                    Brightness.light
                ? Colors.black
                : Colors.white,
      );

  static ButtonStyle iconButtonStyle = ElevatedButton.styleFrom(
    minimumSize: const Size(48, 48),
    padding: const EdgeInsets.all(4),
    shape: const CircleBorder(),
  );
}

extension ThemeExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextStyle get displayStyle => extract(theme.textTheme.displayLarge!);
  TextStyle get titleStyle => extract(theme.textTheme.headlineLarge!);
  TextStyle get headlineStyle => extract(theme.textTheme.headlineSmall!);
  TextStyle get labelStyle => extract(theme.textTheme.labelLarge!);
  TextStyle get largeLabelStyle => extract(theme.textTheme.titleMedium!);

  ButtonStyle get lightElevatedButtonStyle =>
      AppTheme.coloredElevatedButton(theme.canvasColor);
}

TextStyle extract(TextStyle original) => TextStyle(fontSize: original.fontSize);

extension CustomThemeAssets on ThemeData {
  String get svgLogoAsset => brightness == Brightness.dark
      ? AppImages.logoWhiteSvg
      : AppImages.logoBlackSvg;
  String get yinYangAsset => AppImages.logoYinYangSvg;
}

class ThemeBuilder {
  static ThemeData buildTheme(
    Brightness brightness, {
    required bool highContrast,
  }) {
    bool isDarkMode = brightness == Brightness.dark;

    final colorScheme = switch ((brightness, highContrast)) {
      (Brightness.dark, true) => ColorScheme.highContrastDark(
          primary: AppTheme.offWhiteBright,
          onPrimary: AppTheme.grey,
          onSecondary: AppTheme.offWhiteBright,
          secondary: AppTheme.darkGreen,
          secondaryContainer: AppTheme.darkGreen,
          outline: AppTheme.offWhiteBright.withValues(alpha: 0.8),
          outlineVariant: AppTheme.offWhiteBright.withValues(alpha: 0.8),
          surface: AppTheme.grey,
          onSurface: AppTheme.offWhiteBright,
          surfaceTint: AppTheme.darkerGrey,
          shadow: AppTheme.offWhiteBright.withValues(alpha: 0.2),
          error: AppTheme.darkRed,
          scrim: AppTheme.offWhiteBright.withValues(alpha: 0.8),
          tertiary: AppTheme.offWhiteBright,
          onTertiary: AppTheme.offWhiteBright,
          onTertiaryContainer: AppTheme.newPostButtonDark,
        ),
      (Brightness.dark, false) => ColorScheme.dark(
          primary: AppTheme.offWhite,
          onPrimary: AppTheme.lightBlueGrey,
          onSecondary: AppTheme.offWhite,
          secondary: AppTheme.darkGreen,
          secondaryContainer: AppTheme.darkGreen,
          outline: AppTheme.outlineGrey.withValues(alpha: 0.3),
          outlineVariant: AppTheme.outlineGrey.withValues(alpha: 0.3),
          surface: AppTheme.lightBlueGrey,
          onSurface: AppTheme.offWhite,
          surfaceTint: AppTheme.darkBlueGrey,
          shadow: Colors.white.withValues(alpha: 0.08),
          error: AppTheme.darkRed,
          scrim: AppTheme.outlineGrey.withValues(alpha: 0.3),
          tertiary: AppTheme.forumLineDark,
          onTertiary: AppTheme.buttonGrey,
          onTertiaryContainer: AppTheme.newPostButtonDark,
        ),
      (Brightness.light, true) => ColorScheme.highContrastLight(
          primary: AppTheme.darkBlueFg,
          secondary: AppTheme.lightGreen,
          onSecondary: AppTheme.darkBlueFg,
          secondaryContainer: AppTheme.lightGreen,
          tertiaryContainer: Colors.white,
          outline: AppTheme.darkerGrey,
          outlineVariant: AppTheme.darkerGrey,
          surface: Colors.white,
          shadow: AppTheme.darkerGrey.withValues(alpha: 0.2),
          surfaceTint: AppTheme.lighterBlueBg,
          error: AppTheme.darkRed,
          scrim: AppTheme.darkerGrey,
          tertiary: AppTheme.darkBlueFg,
          onTertiary: AppTheme.darkBlueFg,
          onTertiaryContainer: Colors.white,
        ),
      (Brightness.light, false) => ColorScheme.light(
          primary: AppTheme.darkBlueFg,
          secondary: AppTheme.lightGreen,
          onSecondary: AppTheme.darkBlueFg,
          secondaryContainer: AppTheme.lightGreen,
          tertiaryContainer: Colors.white,
          outline: AppTheme.outlineGrey.withValues(alpha: 0.8),
          outlineVariant: AppTheme.outlineGrey.withValues(alpha: 0.8),
          surfaceTint: Colors.white,
          shadow: Colors.black.withValues(alpha: 0.08),
          surface: AppTheme.lightBlueBg,
          error: AppTheme.darkRed,
          scrim: AppTheme.outlineGrey.withValues(alpha: 0.3),
          tertiary: AppTheme.forumLineLight,
          onTertiary: AppTheme.lightGrey.withValues(alpha: 0.8),
          onTertiaryContainer: Colors.white,
        ),
    };

    // Create the base theme
    ThemeData baseTheme = ThemeData.from(
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: GoogleFonts.notoSansTextTheme(
        const TextTheme(
          headlineLarge: TextStyle(color: AppTheme.darkBlueFg),
        ),
      ).apply(
        fontFamily: 'Noto Sans',
        fontFamilyFallback: const ['sans-serif'],
      ),
    );

    // Apply the border style based on the highContrast flag

    // Shared properties
    var inputBorder =
        (highContrast ? OutlineInputBorder.new : UnderlineInputBorder.new)(
      borderSide: BorderSide(
        color: colorScheme.outline,
        style: BorderStyle.solid,
      ),
    );

    final borderRadius = BorderRadius.circular(12.0);

    return baseTheme.copyWith(
      focusColor: colorScheme.shadow,
      scaffoldBackgroundColor: colorScheme.surfaceTint,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        hoverColor: colorScheme.shadow,
        focusColor: colorScheme.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
        ),
      ),
      hoverColor: colorScheme.shadow,
      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        fillColor: colorScheme.surface,
        filled: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder,
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStateProperty.all(const EdgeInsets.all(16)),
          shape: WidgetStateProperty.all(
            const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(32)),
            ),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStateProperty.all(const EdgeInsets.all(16)),
          shape: WidgetStateProperty.all(
            const CircleBorder(),
          ),
        ),
      ),
      pageTransitionsTheme: NoTransitions(),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
      // buttonTheme: baseTheme.buttonTheme.copyWith(
      //   shape: RoundedRectangleBorder(
      //     borderRadius: borderRadius,
      //   ),
      //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      // ),
      popupMenuTheme: baseTheme.popupMenuTheme.copyWith(
        color: colorScheme.surfaceTint,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: colorScheme.outline,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: highContrast
              ? (isDarkMode ? Colors.white : AppTheme.darkBlueFg)
              : (isDarkMode ? AppTheme.offWhite : AppTheme.darkBlueFg),
          foregroundColor: highContrast
              ? (isDarkMode ? Colors.black : Colors.white)
              : (isDarkMode ? AppTheme.darkBlueGrey : Colors.white),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
          ),
        ),
      ),
      chipTheme: baseTheme.chipTheme.copyWith(
        side: BorderSide(
          width: 0.8,
          color: colorScheme.outline,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        selectedColor: colorScheme.secondary,
        backgroundColor: colorScheme.surface,
      ),
      navigationRailTheme: baseTheme.navigationRailTheme.copyWith(
        useIndicator: true,
        indicatorColor: isDarkMode ? AppTheme.offWhite : AppTheme.darkBlueFg,
        selectedIconTheme: IconThemeData(
          color: isDarkMode ? AppTheme.lightBlueGrey : Colors.white,
        ),
        unselectedLabelTextStyle: baseTheme.textTheme.labelMedium,
        selectedLabelTextStyle: baseTheme.textTheme.labelMedium,
      ),
      navigationBarTheme: baseTheme.navigationBarTheme.copyWith(
        indicatorColor: isDarkMode ? AppTheme.offWhite : AppTheme.darkBlueFg,
        elevation: 16,
        shadowColor: isDarkMode ? AppTheme.darkBlueGrey : AppTheme.darkBlueFg,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: isDarkMode ? AppTheme.lightBlueGrey : Colors.white,
            );
          }
          return null;
        }),
        labelTextStyle: WidgetStatePropertyAll(
          baseTheme.textTheme.labelMedium,
        ),
      ),
      dialogTheme: DialogThemeData(backgroundColor: colorScheme.surfaceTint),
    );
  }
}

class ThemeDropDownButton extends ConsumerWidget {
  const ThemeDropDownButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for the theme setting from the provider
    final ThemeData theme = Theme.of(context);
    final themeSettingAsyncValue = ref.watch(themeProvider);
    final ThemeSetting? themeSetting = themeSettingAsyncValue.when(
      data: (data) => data,
      loading: () => null,
      error: (_, __) => null,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 74,
      ),
      child: DropdownButton<ThemeSetting>(
        value: themeSetting,
        focusColor: theme.colorScheme.surfaceTint,
        style: theme.textTheme.titleSmall,
        items: [
          DropdownMenuItem(
            value: ThemeSetting.system,
            child: Text(context.l10n.system),
          ),
          DropdownMenuItem(
            value: ThemeSetting.light,
            child: Text(context.l10n.light),
          ),
          DropdownMenuItem(
            value: ThemeSetting.dark,
            child: Text(context.l10n.dark),
          ),
        ],
        onChanged: (newSetting) {
          if (newSetting != null) {
            ref.read(themeProvider.notifier).setThemeMode(newSetting);
          }
        },
      ),
    );
  }
}

class ContrastDropDownButton extends ConsumerWidget {
  const ContrastDropDownButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for the theme setting from the provider
    final ThemeData theme = Theme.of(context);
    final contrastSettingAsyncValue = ref.watch(contrastProvider);
    final ContrastSetting? contrastSetting = contrastSettingAsyncValue.when(
      data: (data) => data,
      loading: () => null,
      error: (_, __) => null,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 74,
      ),
      child: DropdownButton<ContrastSetting>(
        value: contrastSetting,
        focusColor: theme.colorScheme.surfaceTint,
        style: theme.textTheme.titleSmall,
        items: [
          DropdownMenuItem(
            value: ContrastSetting.system,
            child: Text(context.l10n.system),
          ),
          DropdownMenuItem(
            value: ContrastSetting.normal,
            child: Text(context.l10n.normal),
          ),
          DropdownMenuItem(
            value: ContrastSetting.high,
            child: Text(context.l10n.high),
          ),
        ],
        onChanged: (newSetting) {
          if (newSetting != null) {
            ref.read(contrastProvider.notifier).setHighContrast(newSetting);
          }
        },
      ),
    );
  }
}

class FontSizeDropDownButton extends ConsumerWidget {
  const FontSizeDropDownButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for the theme setting from the provider
    final ThemeData theme = Theme.of(context);
    final fontSizeSettingAsyncValue = ref.watch(fontSizeProvider);
    final FontSizeSetting? fontSizeSetting = fontSizeSettingAsyncValue.when(
      data: (data) => data,
      loading: () => null,
      error: (_, __) => null,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 74,
      ),
      child: DropdownButton<FontSizeSetting>(
        value: fontSizeSetting,
        focusColor: theme.colorScheme.surfaceTint,
        style: theme.textTheme.titleSmall,
        items: [
          DropdownMenuItem(
            value: FontSizeSetting.system,
            child: Text(context.l10n.system),
          ),
          // DropdownMenuItem(
          //   value: FontSizeSetting.small,
          //   child: Text(context.l10n.small),
          // ),
          DropdownMenuItem(
            value: FontSizeSetting.large,
            child: Text(context.l10n.large),
          ),
          // DropdownMenuItem(
          //   value: FontSizeSetting.extraLarge,
          //   child: Text(context.l10n.extra_large),
          // ),
        ],
        onChanged: (newSetting) {
          if (newSetting != null) {
            ref.read(fontSizeProvider.notifier).setFontSize(newSetting);
          }
        },
      ),
    );
  }
}

StreamChatThemeData buildChatTheme(ThemeData theme) {
  final isDark = theme.brightness == Brightness.dark;

  final customizedTheme = StreamChatThemeData.fromColorAndTextTheme(
    (isDark ? StreamColorTheme.dark() : StreamColorTheme.light()).copyWith(
      accentPrimary: theme.colorScheme.secondary,
    ),
    isDark ? StreamTextTheme.dark() : StreamTextTheme.light(),
  );

  return customizedTheme;
}
