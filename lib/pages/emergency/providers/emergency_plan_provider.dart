import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/model/history_log_entry.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/location_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_history_repository.dart';
import 'package:peer_support_mlmv/pages/emergency/repository/emergency_history_repository_impl.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_repository_provider.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_chat_provider.dart';
import 'package:peer_support_mlmv/pages/emergency/service/emergency_notification_service.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';
import 'package:peer_support_mlmv/util/env.dart';

part 'emergency_plan_provider.freezed.dart';

final emergencyHistoryRepositoryProvider = Provider<EmergencyHistoryRepository>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider).valueOrNull;
  return EmergencyHistoryRepositoryImpl(supabaseClient: supabaseClient);
});



enum SyncStatus { idle, syncing, success, error }

@freezed
class EmergencyPlanUIState with _$EmergencyPlanUIState {
  const factory EmergencyPlanUIState({
    @Default(EmergencyPlan()) EmergencyPlan plan,
    @Default(SyncStatus.idle) SyncStatus syncStatus,
    @Default(true) bool isInitialLoading,
    @Default(true) bool sendSms,
    @Default(true) bool sendEmail,
    @Default('') String whoAreYouWith,
    @Default('') String currentSituation,
    @Default([]) List<EmergencyContact> temporaryContacts,

    // Alert-time attachments: transient, not persisted to Hive/Supabase
    @Default([]) List<MediaItem> attachedMedia,
    @Default(false) bool isEmergencyLive,
    String? activeEmergencySessionId,
    @Default([]) List<HistoryLogEntry> historyEntries,
    @Default('') String selectedIncident,
    @Default('Unknown') String currentLocationAddress,
  }) = _EmergencyPlanUIState;
}


class EmergencyPlanState extends Notifier<EmergencyPlanUIState> {
  @override
  EmergencyPlanUIState build() {
    // Watch the user ID. When it changes (login/logout), this build method 
    // will re-run, effectively resetting the state and re-triggering data load.
    final userIdAsync = ref.watch(currentUserIdProvider);
    
    // We only trigger the load if we have a user.
    // If not, the UI will be blocked by AuthRequiredWidget anyway.
    if (userIdAsync.hasValue && userIdAsync.value != null) {
      _loadInitialData();
    }

    return const EmergencyPlanUIState();
  }



  Future<void> _loadInitialData() async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return;

    // Block logic and explicitly Await the SupabaseClient to ensure repositories don't retrieve null references!
    await ref.read(supabaseClientProvider.future);

    final repo = ref.read(emergencyPlanRepositoryProvider);
    
    // Help debug: Print current local state to console
    await repo.debugPrintBox();


    // 1. Load from Hive for immediate UI update
    final localPlan = await repo.loadFromLocal(userId.value);
    if (localPlan != null) {
      state = state.copyWith(
        plan: localPlan,
      );
    }


    // 2. Fetch from Supabase in background
    final remotePlan = await repo.fetchFromRemote(userId.value);
    if (remotePlan != null) {
      state = state.copyWith(plan: remotePlan);
      // Also update local cache
      await repo.saveToLocal(userId.value, remotePlan);
    }
    
    // 3. Load active session & complete history
    final historyRepo = ref.read(emergencyHistoryRepositoryProvider);
    
    // Check if there's a live incident first
    final activeSession = await historyRepo.fetchActiveSession(userId.value);
    if (activeSession != null) {
      state = state.copyWith(
        activeEmergencySessionId: activeSession.$1,
        selectedIncident: activeSession.$2,
        isEmergencyLive: true,
      );
    }

    // Now fetch the entire historical ledger for the history tab
    final allHistory = await historyRepo.fetchAllHistory(userId.value);
    state = state.copyWith(historyEntries: allHistory);

    state = state.copyWith(isInitialLoading: false);
  }

  void updateField(EmergencyPlan Function(EmergencyPlan) update) {
    state = state.copyWith(plan: update(state.plan));
    _autoSave();
  }

  Future<void> _autoSave() async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return;

    final repo = ref.read(emergencyPlanRepositoryProvider);
    await repo.saveToLocal(userId.value, state.plan);
  }

  Future<void> syncAll() async {
    state = state.copyWith(syncStatus: SyncStatus.syncing);

    try {
      final userId = await ref.read(currentUserIdProvider.future);
      if (userId == null) throw Exception('User not authenticated');

      final repo = ref.read(emergencyPlanRepositoryProvider);
      await repo.saveToRemote(userId.value, state.plan);
      
      state = state.copyWith(syncStatus: SyncStatus.success);
    } catch (e) {
      state = state.copyWith(syncStatus: SyncStatus.error);
    }
  }


  void selectIncident({required String incident}) {
    state = state.copyWith(
      selectedIncident: state.selectedIncident == incident ? '' : incident,
    );
  }

  void addContact(EmergencyContact contact) {
    state = state.copyWith(
      plan: state.plan.copyWith(
        contacts: [...state.plan.contacts, contact],
      ),
    );
    _autoSave();
  }

  void removeContact(EmergencyContact contact) {
    state = state.copyWith(
      plan: state.plan.copyWith(
        contacts: state.plan.contacts.where((c) => c != contact).toList(),
      ),
    );
    _autoSave();
  }

  void updateContact(int index, EmergencyContact contact) {
    final newContacts = [...state.plan.contacts];
    newContacts[index] = contact;
    state = state.copyWith(
      plan: state.plan.copyWith(contacts: newContacts),
    );
    _autoSave();
  }

  void toggleSms({required bool value}) {
    state = state.copyWith(sendSms: value);
  }

  void toggleEmail({required bool value}) {
    state = state.copyWith(sendEmail: value);
  }

  void updateWhoAreYouWith({required String value}) {
    state = state.copyWith(whoAreYouWith: value);
  }

  void updateCurrentSituation({required String value}) {
    state = state.copyWith(currentSituation: value);
  }

  void updateCurrentLocationAddress({required String address}) {
    state = state.copyWith(currentLocationAddress: address);
  }

  void addTemporaryContact({required EmergencyContact contact}) {
    state = state.copyWith(
      temporaryContacts: [...state.temporaryContacts, contact],
    );
  }

  void removeTemporaryContact({required EmergencyContact contact}) {
    state = state.copyWith(
      temporaryContacts: state.temporaryContacts.where((c) => c != contact).toList(),
    );
  }

  void addMedia({required MediaItem media}) {
    state = state.copyWith(
      attachedMedia: [...state.attachedMedia, media],
    );
  }

  void removeMedia({required MediaItem media}) {
    state = state.copyWith(
      attachedMedia: state.attachedMedia
          .where((m) => m.id != media.id)
          .toList(),
    );
  }

  void setEmergencyLive({required bool value}) {
    state = state.copyWith(isEmergencyLive: value);
  }

  Future<void> startEmergency({
    required String type, 
    String? fullMessage, 
    String? locationMessage,
    bool isTrackingEnabled = true,
  }) async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return;

    final repo = ref.read(emergencyHistoryRepositoryProvider);
    final sessionId = await repo.startSession(userId.value, type);

    if (sessionId != null) {
      final notificationMessage = fullMessage ?? "Who: ${state.whoAreYouWith}\nSituation: ${state.currentSituation}";
      
      // Add a log with the SIMPLE string for Supabase
      await repo.addEmergencyUpdate(
        userId.value, 
        sessionId, 
        'STARTED', 
        message: "Broadcasted emergency with complete plan",
      );

      final chatRepo = ref.read(emergencyChatRepositoryProvider);
      final supporterIds = await fetchChatPartnerUserIds(ref, userId.value);
      final ownerName =
          state.plan.fullName.isEmpty ? 'A user' : state.plan.fullName;
      await chatRepo.setupGroupRoom(
        sessionId: sessionId,
        ownerId: userId.value,
        supporterUserIds: supporterIds,
        ownerDisplayName: ownerName,
        incidentType: type,
      );

      // 2. Prepare any attached photos FIRST to get public URLs for the initial alert
      final List<String> imageUrls = [];
      if (state.attachedMedia.isNotEmpty) {
        for (final media in state.attachedMedia) {
          final publicUrl = await repo.addEmergencyUpdate(
            userId.value, 
            sessionId, 
            'ATTACHMENT', 
            image: media,
          );
          if (publicUrl != null) {
            imageUrls.add(publicUrl);
          }
        }
      }

      // 3. Trigger Notifications with the FULL message AND public image URLs
      await EmergencyNotificationService.sendEmergencyAlert(
        senderName: state.plan.fullName.isEmpty ? "A user" : state.plan.fullName,
        incidentType: type,
        logType: 'STARTED',
        message: "$notificationMessage${locationMessage != null ? "\n$locationMessage" : ""}",
        trackingUrl: "https://peer-support-mlmv.web.app/track.html?id=$sessionId",
        contacts: state.plan.contacts,
        // contacts: [...state.plan.contacts, ...state.temporaryContacts], /// Added but nor enable due to confirmation
        imageUrls: imageUrls,
        showTrackingUrl: isTrackingEnabled,
        sendSms: state.sendSms,
        sendEmail: state.sendEmail,
      );

      /// Added this portion for the history entries to be added when the emergency is started ||
      final now = DateTime.now();
      final List<HistoryLogEntry> newEntries = [
        HistoryLogEntry(
          type: type,
          timestamp: now,
          isMarkedSafe: false,
          updateMessage: "Broadcasted emergency with complete plan",
        ),
        ...state.attachedMedia.map((media) => HistoryLogEntry(
              type: type,
              timestamp: now.add(const Duration(milliseconds: 1)),
              isMarkedSafe: false,
              updateImage: media,
            )),
      ];

      state = state.copyWith(
        isEmergencyLive: true,
        activeEmergencySessionId: sessionId,
        attachedMedia: [], // Clear photos after successful broadcast
        historyEntries: [...newEntries, ...state.historyEntries],
      );
    }
  }

  Future<void> markEmergencySafe() async {
    final userId = await ref.read(currentUserIdProvider.future);
    final sessionId = state.activeEmergencySessionId;
    if (userId == null || sessionId == null) return;

    final repo = ref.read(emergencyHistoryRepositoryProvider);
    await repo.markSessionSafe(userId.value, sessionId);

    final ownerName =
        state.plan.fullName.isEmpty ? 'A user' : state.plan.fullName;
    await ref.read(emergencyChatRepositoryProvider).sendSystemMessage(
          sessionId: sessionId,
          senderId: userId.value,
          body: '$ownerName marked the emergency as safe. This chat is now closed.',
        );

    final currentIncidentType = state.selectedIncident;

    final entry = HistoryLogEntry(
      type: currentIncidentType,
      timestamp: DateTime.now(),
      isMarkedSafe: true,
    );
    state = state.copyWith(
      isEmergencyLive: false,
      activeEmergencySessionId: null,
      historyEntries: [entry, ...state.historyEntries],
    );
  }

  Future<void> addEmergencyUpdate({String? message, MediaItem? image, bool isTrackingEnabled = true}) async {
    if (message == null && image == null) return;
    
    final userId = await ref.read(currentUserIdProvider.future);
    final sessionId = state.activeEmergencySessionId;
    if (userId == null || sessionId == null) return;

    // Send to repository securely allowing image network upload internally
    final repo = ref.read(emergencyHistoryRepositoryProvider);
    final publicUrl = await repo.addEmergencyUpdate(userId.value, sessionId, 'UPDATE', message: message, image: image);

    // Trigger Notifications (Temporary solution until Firebase billing is enabled)
    await EmergencyNotificationService.sendEmergencyAlert(
      senderName: state.plan.fullName.isEmpty ? "A user" : state.plan.fullName,
      incidentType: state.selectedIncident.isEmpty ? "Unknown" : state.selectedIncident,
      logType: 'UPDATE',
      message: message ?? (image != null ? "Shared a photo" : null),
      trackingUrl: "https://peer-support-mlmv.web.app/track.html?id=$sessionId",
      contacts: state.plan.contacts,
      imageUrls: publicUrl != null ? [publicUrl] : null,
      showTrackingUrl: isTrackingEnabled,
      sendSms: state.sendSms,
      sendEmail: state.sendEmail,
    );

    final currentIncidentType = state.selectedIncident;

    final entry = HistoryLogEntry(
      type: currentIncidentType,
      timestamp: DateTime.now(),
      isMarkedSafe: false,
      updateMessage: message,
      updateImage: image,
    );
    state = state.copyWith(
      historyEntries: [entry, ...state.historyEntries],
    );
  }

  Future<void> broadcastLiveUpdate({required String type, required String fullMessage, bool isTrackingEnabled = true}) async {
    final userId = await ref.read(currentUserIdProvider.future);
    final sessionId = state.activeEmergencySessionId;
    if (userId == null || sessionId == null) return;

    final repo = ref.read(emergencyHistoryRepositoryProvider);

    // 1. Add log entry for the broadcast
    await repo.addEmergencyUpdate(
      userId.value, 
      sessionId, 
      'UPDATE', 
      message: "Manual broadcast with latest situation/context",
    );

    // 2. Prepare any attached photos FIRST to get public URLs
    final List<String> imageUrls = [];
    if (state.attachedMedia.isNotEmpty) {
      for (final media in state.attachedMedia) {
        final publicUrl = await repo.addEmergencyUpdate(
          userId.value, 
          sessionId, 
          'ATTACHMENT', 
          image: media,
        );
        if (publicUrl != null) {
          imageUrls.add(publicUrl);
        }
      }
    }

    // 3. Trigger Notifications with the FULL message AND public image URLs
    await EmergencyNotificationService.sendEmergencyAlert(
      senderName: state.plan.fullName.isEmpty ? "A user" : state.plan.fullName,
      incidentType: type,
      logType: 'UPDATE',
      message: fullMessage,
      trackingUrl: "https://peer-support-mlmv.web.app/track.html?id=$sessionId",
      contacts: state.plan.contacts,
      // contacts: [...state.plan.contacts, ...state.temporaryContacts], /// Added but nor enable due to confirmation
      imageUrls: imageUrls,
      showTrackingUrl: isTrackingEnabled,
      sendSms: state.sendSms,
      sendEmail: state.sendEmail,
    );

    // 4. Update local history entries for immediate feedback
    final now = DateTime.now();
    final List<HistoryLogEntry> newEntries = [
      HistoryLogEntry(
        type: type,
        timestamp: now,
        isMarkedSafe: false,
        updateMessage: "Manual broadcast with latest situation/context",
      ),
      ...state.attachedMedia.map((media) => HistoryLogEntry(
            type: type,
            timestamp: now.add(const Duration(milliseconds: 1)),
            isMarkedSafe: false,
            updateImage: media,
          )),
    ];

    // Clear attached media after broadcast
    state = state.copyWith(
      attachedMedia: [],
      historyEntries: [...newEntries, ...state.historyEntries],
    );
  }
}

final emergencyPlanStateProvider =
    NotifierProvider<EmergencyPlanState, EmergencyPlanUIState>(
  EmergencyPlanState.new,
);



