import 'package:ferry/typed_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/chats.req.gql.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_chat_repository.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_chat_repository_impl.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/db.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';
import 'package:peer_support_mlmv/state/user.dart';

final emergencyChatRepositoryProvider = Provider<EmergencyChatRepository>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider).valueOrNull;
  return EmergencyChatRepositoryImpl(supabaseClient: supabaseClient);
});

final emergencyChatMessagesProvider =
    StreamProvider.family<List<EmergencyChatMessage>, String>((ref, sessionId) {
  final repo = ref.watch(emergencyChatRepositoryProvider);
  return repo.watchMessages(sessionId);
});

/// Live emergency session where the current user joined as a supporter.
final supporterLiveEmergencySessionProvider = FutureProvider<String?>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return null;
  final repo = ref.watch(emergencyChatRepositoryProvider);
  return repo.fetchLiveSessionAsParticipant(userId.value);
});

/// App user IDs to invite to the emergency group room (chat partners).
Future<List<String>> fetchChatPartnerUserIds(Ref ref, String userId) async {
  final ferryClient = await ref.read(ferryClientProvider.future);
  final response = await ferryClient.get(
    GChatFromUserIdReq(
      (b) => b
        ..vars.user_id.value = userId
        ..fetchPolicy = FetchPolicy.NetworkOnly,
    ),
  );

  final partnerIds = <String>{};
  for (final chat in response.supporter_chats) {
    if (chat.user_id.value != userId) {
      partnerIds.add(chat.user_id.value);
    }
    if (chat.supporter_id.value != userId) {
      partnerIds.add(chat.supporter_id.value);
    }
  }
  return partnerIds.toList();
}

Future<bool> sendEmergencyChatMessage(
  WidgetRef ref, {
  required String sessionId,
  required String body,
}) async {
  final userId = await ref.read(currentUserIdProvider.future);
  if (userId == null) return false;

  final senderName = await ref
      .read(publicUserProvider(userId).future)
      .then((user) => user.name)
      .catchError((_) => 'User');

  return ref.read(emergencyChatRepositoryProvider).sendMessage(
        sessionId: sessionId,
        senderId: userId.value,
        senderName: senderName,
        body: body,
      );
}
