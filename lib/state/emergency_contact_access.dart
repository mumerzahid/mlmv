import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/model/user.dart';

// LEGACY (login invite flow — replaced by guest chat):
// import 'package:peer_support_mlmv/state/auth.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// String emergencyInviteAccessPrefsKey(UserId userId) =>
//     'emergency_invite_access_only_${userId.value}';
//
// final hasEmergencyContactOnlyAccessProvider = FutureProvider<bool>((ref) async {
//   final fromJwt =
//       await ref.watch(currentUserIsEmergencyContactOnlyProvider.future);
//   if (fromJwt) return true;
//   ...
// });

/// Always false — SMS/email invitees use guest chat; no restricted app nav.
final hasEmergencyContactOnlyAccessProvider =
    FutureProvider<bool>((ref) async => false);

@Deprecated('Guest chat replaced login invite flow')
Future<void> markEmergencyInviteContactAccess(UserId userId) async {}

@Deprecated('Guest chat replaced login invite flow')
Future<void> clearEmergencyInviteContactAccess(UserId userId) async {}

/// LEGACY: route guard for invite-only users. No longer enforced.
@Deprecated('Guest chat replaced login invite flow')
bool isAllowedRouteForEmergencyInviteContact(String location) => true;
