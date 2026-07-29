import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Opaque guest invite token: session + name are not readable in the URL.
///
/// Format (current): hex(XOR(utf8(json({s,n})))) — SMS/email safe (0-9a-f only).
/// Legacy: base64url(XOR(...)) still accepted when opening older links.
class GuestInvitePayload {
  const GuestInvitePayload({
    required this.sessionId,
    this.name,
  });

  final String sessionId;
  final String? name;

  @override
  String toString() =>
      'GuestInvitePayload(sessionId: $sessionId, name: $name)';
}

const _obfuscationKey = 'mlmv-guest-invite-v1';

List<int> _xor(List<int> bytes) {
  final key = utf8.encode(_obfuscationKey);
  return List<int>.generate(
    bytes.length,
    (i) => bytes[i] ^ key[i % key.length],
  );
}

GuestInvitePayload? _payloadFromJsonBytes(List<int> jsonBytes) {
  try {
    final map = jsonDecode(utf8.decode(jsonBytes));
    if (map is! Map) return null;
    final sessionId = map['s']?.toString().trim() ?? '';
    if (sessionId.isEmpty) return null;
    final name = map['n']?.toString().trim();
    return GuestInvitePayload(
      sessionId: sessionId,
      name: (name != null && name.isNotEmpty) ? name : null,
    );
  } catch (e) {
    debugPrint('[GuestInvite] JSON parse failed: $e');
    return null;
  }
}

String encodeGuestInviteToken({
  required String sessionId,
  String? name,
}) {
  final trimmedName = name?.trim();
  final payload = <String, String>{
    's': sessionId.trim(),
    if (trimmedName != null && trimmedName.isNotEmpty) 'n': trimmedName,
  };
  final jsonBytes = utf8.encode(jsonEncode(payload));
  final xored = _xor(jsonBytes);
  // Hex only — avoids +/=/_/- corruption in SMS/email clients.
  return xored.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

GuestInvitePayload? decodeGuestInviteToken(String? token) {
  if (token == null) return null;
  var raw = token.trim();
  if (raw.isEmpty) return null;

  // Undo common transport mangling.
  raw = raw.replaceAll(RegExp(r'\s+'), '');
  try {
    if (raw.contains('%')) {
      raw = Uri.decodeComponent(raw);
    }
  } catch (_) {
    // keep raw
  }

  // Current format: hex
  if (RegExp(r'^[0-9a-fA-F]+$').hasMatch(raw) && raw.length.isEven) {
    try {
      final bytes = <int>[
        for (var i = 0; i < raw.length; i += 2)
          int.parse(raw.substring(i, i + 2), radix: 16),
      ];
      final payload = _payloadFromJsonBytes(_xor(bytes));
      if (payload != null) return payload;
    } catch (e) {
      debugPrint('[GuestInvite] hex decode failed: $e');
    }
  }

  // Legacy format: base64url
  try {
    var padded = raw;
    final mod = padded.length % 4;
    if (mod > 0) {
      padded = padded.padRight(padded.length + (4 - mod), '=');
    }
    final decoded = _xor(base64Url.decode(padded));
    return _payloadFromJsonBytes(decoded);
  } catch (e) {
    debugPrint('[GuestInvite] base64 decode failed: $e');
    return null;
  }
}

/// Resolves guest invite from opaque token, with legacy plain fallbacks.
GuestInvitePayload? resolveGuestInviteFromQuery(Map<String, String> query) {
  final token = query['invite'] ?? query['i'];
  final fromToken = decodeGuestInviteToken(token);
  if (fromToken != null) return fromToken;

  final sessionId = (query['session'] ?? '').trim();
  if (sessionId.isEmpty) return null;
  final name = (query['name'] ?? '').trim();
  return GuestInvitePayload(
    sessionId: sessionId,
    name: name.isEmpty ? null : name,
  );
}

/// Query params from [uri], including `?` inside a hash fragment when present.
Map<String, String> queryParametersIncludingFragment(Uri uri) {
  final merged = <String, String>{...uri.queryParameters};
  final fragment = uri.fragment;
  if (fragment.isEmpty) return merged;

  final qIndex = fragment.indexOf('?');
  if (qIndex < 0 || qIndex >= fragment.length - 1) return merged;
  merged.addAll(Uri.splitQueryString(fragment.substring(qIndex + 1)));
  return merged;
}

/// Merges GoRouter + browser URI query (Flutter web often needs Uri.base).
/// Prefers a payload that includes the invitee name when multiple sources differ.
GuestInvitePayload? resolveGuestInviteFromUris(Iterable<Uri> uris) {
  GuestInvitePayload? best;
  for (final uri in uris) {
    final invite =
        resolveGuestInviteFromQuery(queryParametersIncludingFragment(uri));
    debugPrint('[GuestInvite] from $uri => $invite');
    if (invite == null) continue;
    if (best == null) {
      best = invite;
      continue;
    }
    final bestHasName = best.name?.trim().isNotEmpty == true;
    final inviteHasName = invite.name?.trim().isNotEmpty == true;
    if (!bestHasName && inviteHasName) {
      best = invite;
    } else if (best.sessionId.trim().isEmpty &&
        invite.sessionId.trim().isNotEmpty) {
      best = invite;
    } else if (bestHasName &&
        inviteHasName &&
        best.sessionId.trim().isEmpty &&
        invite.sessionId.trim().isNotEmpty) {
      best = invite;
    }
  }
  debugPrint('[GuestInvite] resolved => $best');
  return best;
}
