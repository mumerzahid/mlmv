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

/// Merges GoRouter + browser URI query (Flutter web often needs Uri.base).
GuestInvitePayload? resolveGuestInviteFromUris(Iterable<Uri> uris) {
  final merged = <String, String>{};
  for (final uri in uris) {
    merged.addAll(uri.queryParameters);
  }
  final invite = resolveGuestInviteFromQuery(merged);
  debugPrint(
    '[GuestInvite] resolve from ${uris.map((u) => u.toString()).join(' | ')} '
    '=> $invite',
  );
  return invite;
}
