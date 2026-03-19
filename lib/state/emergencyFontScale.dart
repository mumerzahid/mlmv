import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks the font scaling offset for the emergency module.
/// Range: -1 to +2 points.
final emergencyFontScaleProvider = StateProvider<int>((ref) => 0);
