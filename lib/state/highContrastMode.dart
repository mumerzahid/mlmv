import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Define the enum for contrast settings
enum ContrastSetting {
  system,
  normal,
  high,
}

// Extension on ContrastSetting to handle index and SharedPreferences storage
extension ContrastSettingExtension on ContrastSetting {
  int get toIndex => index;

  // static ContrastSetting fromIndex(int index) {
  //   switch (index) {
  //     case 1:
  //       return ContrastSetting.normal;
  //     case 2:
  //       return ContrastSetting.high;
  //     default:
  //       return ContrastSetting.system;
  //   }
  // }
}

const _contrastSettingKey = 'contrastSetting';

final contrastProvider =
    AsyncNotifierProvider<HighContrastNotifier, ContrastSetting>(
  () => HighContrastNotifier(),
);

class HighContrastNotifier extends AsyncNotifier<ContrastSetting> {
  HighContrastNotifier();

  @override
  FutureOr<ContrastSetting> build() async {
    final prefs = await SharedPreferences.getInstance();
    return ContrastSetting.values[prefs.getInt(_contrastSettingKey) ?? 0];
  }

  Future<void> setHighContrast(ContrastSetting setting) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_contrastSettingKey, setting.toIndex);
    state = AsyncValue.data(setting);
  }
}
