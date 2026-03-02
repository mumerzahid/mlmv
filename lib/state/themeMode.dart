import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Define the enum for theme settings
enum ThemeSetting {
  system,
  light,
  dark,
}

// Extension on ThemeSetting to handle index and SharedPreferences storage
extension ThemeSettingExtension on ThemeSetting {
  int get toIndex => index;

  // static ThemeSetting fromIndex(int index) {
  //   switch (index) {
  //     case 1:
  //       return ThemeSetting.light;
  //     case 2:
  //       return ThemeSetting.dark;
  //     default:
  //       return ThemeSetting.system;
  //   }
  // }
}

const _themeSettingKey = 'themeSetting';

final themeProvider = AsyncNotifierProvider<ThemeNotifier, ThemeSetting?>(
  () => ThemeNotifier(),
);

class ThemeNotifier extends AsyncNotifier<ThemeSetting?> {
  ThemeNotifier();

  @override
  FutureOr<ThemeSetting?> build() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeSetting.values[prefs.getInt(_themeSettingKey) ?? 0];
  }

  void setThemeMode(ThemeSetting setting) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeSettingKey, setting.toIndex);
    state = AsyncData(setting);
  }
}
