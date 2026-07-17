import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peer_support_mlmv/model/user.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_chat_message.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_chat_repository.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_chat_repository_impl.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';
import 'package:peer_support_mlmv/state/user.dart';

final emergencyChatRepositoryProvider = Provider<EmergencyChatRepository>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider).valueOrNull;
  return EmergencyChatRepositoryImpl(supabaseClient: supabaseClient);
});

final emergencyChatMessagesProvider =
    StreamProvider.family<List<EmergencyChatMessage>, String>((ref, sessionId) async* {
  final client = await ref.watch(supabaseClientProvider.future);
  final repo = EmergencyChatRepositoryImpl(supabaseClient: client);
  yield* repo.watchMessages(sessionId);
});

final emergencyChatParticipantsProvider =
    StreamProvider.family<List<EmergencyChatParticipant>, String>(
        (ref, sessionId) async* {
  final client = await ref.watch(supabaseClientProvider.future);
  final repo = EmergencyChatRepositoryImpl(supabaseClient: client);
  yield* repo.watchParticipants(sessionId);
});
/// Supporters shown on the Discover page (verified + current filter rules).
/// Legacy: kept for potential admin tooling; live chat now uses plan contacts.
final availableEmergencyChatSupportersProvider =
    FutureProvider<List<User>>((ref) async {
  return ref.watch(filteredSupportersProvider.future);
});
/// Live emergency session where the current user joined as a supporter.
final supporterLiveEmergencySessionProvider =
    StreamProvider<String?>((ref) async* {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) {
    yield null;
    return;
  }
  final client = await ref.watch(supabaseClientProvider.future);
  final repo = EmergencyChatRepositoryImpl(supabaseClient: client);
  yield* repo.watchLiveSessionAsParticipant(userId.value);
});

/// Latest emergency session (live or ended) for a supporter participant.
final supporterEmergencyChatSessionProvider =
    FutureProvider<String?>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return null;
  final repo = ref.watch(emergencyChatRepositoryProvider);
  return repo.fetchLatestSupporterSession(userId.value);
});

Future<bool> sendEmergencyChatMessage(
  WidgetRef ref, {
  required String sessionId,
  required String body,
  EmergencyChatMessageType messageType = EmergencyChatMessageType.text,
}) async {
  final userId = await ref.read(currentUserIdProvider.future);
  if (userId == null) return false;

  final supabaseClient = await ref.read(supabaseClientProvider.future);
  final repo = EmergencyChatRepositoryImpl(supabaseClient: supabaseClient);

  final senderName = await ref
      .read(publicUserProvider(userId).future)
      .then((user) => user.name)
      .catchError((_) => 'User');

  return repo.sendMessage(
    sessionId: sessionId,
    senderId: userId.value,
    senderName: senderName,
    body: body,
    messageType: messageType,
  );
}

Future<void> pingEmergencyChatPresence(
  WidgetRef ref, {
  required String sessionId,
}) async {
  final userId = await ref.read(currentUserIdProvider.future);
  if (userId == null) return;

  final supabaseClient = await ref.read(supabaseClientProvider.future);
  final repo = EmergencyChatRepositoryImpl(supabaseClient: supabaseClient);
  await repo.updatePresence(
    sessionId: sessionId,
    userId: userId.value,
  );
}
