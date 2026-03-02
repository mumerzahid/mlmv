import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/util/functional.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Define the enum for contrast settings
enum FontSizeSetting {
  // small,
  system,
  large,
  // extraLarge,
}

// Extension on ContrastSetting to handle index and SharedPreferences storage
extension FontSizeSettingExtension on FontSizeSetting {
  int get toIndex => index;
}

const _fontSizeSettingKey = 'fontSizeSetting';

final fontSizeProvider =
    AsyncNotifierProvider<FontSizeNotifier, FontSizeSetting>(
  () => FontSizeNotifier(),
);

class FontSizeNotifier extends AsyncNotifier<FontSizeSetting> {
  FontSizeNotifier();

  @override
  FutureOr<FontSizeSetting> build() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs
            .getInt(_fontSizeSettingKey)
            ?.call(FontSizeSetting.values.elementAtOrNull) ??
        FontSizeSetting.system;
  }

  Future<void> setFontSize(FontSizeSetting setting) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_fontSizeSettingKey, setting.toIndex);
    state = AsyncValue.data(setting);
  }
}
