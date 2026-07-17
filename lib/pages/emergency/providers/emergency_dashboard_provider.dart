import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Provider to manage the active tab index of the Emergency Dashboard.
/// 0: Plan, 1: Emergency, 2: History
final emergencyTabIndexProvider = StateProvider<int>((ref) => 0);

/// Set after a successful invite claim so History can show chat immediately.
final joinedEmergencyChatSessionProvider = StateProvider<String?>((ref) => null);
