import 'package:flutter/foundation.dart';

// LEGACY — stored session id across Auth0 redirect during login invite flow.
// Guest chat no longer uses Auth0; kept as no-ops for any stale references.

// import 'package:universal_html/html.dart' as html;
// const _pendingInviteSessionKey = 'pending_emergency_chat_invite_session';

@Deprecated('Guest chat replaced login invite flow')
void persistEmergencyInviteSessionId(String sessionId) {
  debugPrint(
    '[LegacyInvite] persistEmergencyInviteSessionId ignored (guest chat)',
  );
}

@Deprecated('Guest chat replaced login invite flow')
String? readPersistedEmergencyInviteSessionId() => null;

@Deprecated('Guest chat replaced login invite flow')
void clearPersistedEmergencyInviteSessionId() {}
