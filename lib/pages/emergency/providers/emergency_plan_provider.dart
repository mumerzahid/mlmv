import 'package:flutter/foundation.dart';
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
import 'package:peer_support_mlmv/pages/emergency/service/emergency_contact_invite_service.dart';
import 'package:peer_support_mlmv/pages/emergency/service/emergency_notification_service.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_live_chat_contacts.dart';
import 'package:peer_support_mlmv/state/media_service.dart';
import 'package:peer_support_mlmv/state/supabase_client.dart';
import 'package:peer_support_mlmv/state/user.dart';
import 'package:peer_support_mlmv/util/app_web_origin.dart';
import 'package:peer_support_mlmv/util/debug_log_full.dart';

part 'emergency_plan_provider.freezed.dart';

final emergencyHistoryRepositoryProvider =
    Provider<EmergencyHistoryRepository>((ref) {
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
    @Default(false) bool enableLiveChat,
    @Default(false) bool liveChatIncludePlanContacts,
    @Default(false) bool liveChatIncludeTemporaryContacts,
  }) = _EmergencyPlanUIState;
}

class EmergencyPlanState extends Notifier<EmergencyPlanUIState> {
  String? _loadedForUserId;
  bool _initialDataLoadInProgress = false;

  @override
  EmergencyPlanUIState build() {
    // Watch the user ID. When it changes (login/logout), this build method
    // will re-run, effectively resetting the state and re-triggering data load.
    final userIdAsync = ref.watch(currentUserIdProvider);
    final userId = userIdAsync.valueOrNull?.value;

    // We only trigger the load if we have a user.
    // If not, the UI will be blocked by AuthRequiredWidget anyway.
    if (userId != null && userId != _loadedForUserId) {
      _loadInitialData();
    }

    return const EmergencyPlanUIState();
  }

  Future<void> _loadInitialData() async {
    if (_initialDataLoadInProgress) return;

    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return;

    _initialDataLoadInProgress = true;
    try {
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
      await _applyActiveSessionFromServer(userId.value);

      // Full ledger for resolved/past sessions; live session keeps its own log above.
      final historyRepo = ref.read(emergencyHistoryRepositoryProvider);
      final allHistory = await historyRepo.fetchAllHistory(userId.value);
      if (!state.isEmergencyLive) {
        state = state.copyWith(historyEntries: allHistory);
      }

      state = state.copyWith(isInitialLoading: false);
      _loadedForUserId = userId.value;
    } finally {
      _initialDataLoadInProgress = false;
    }
  }

  /// Keeps the History tab in sync when it is already visible (e.g. declare
  /// completed while the user is on History, or Supabase was slow on first load).
  Future<void> refreshLiveSessionForHistoryTab() async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return;

    await ref.read(supabaseClientProvider.future);
    await _applyActiveSessionFromServer(userId.value);
  }

  Future<void> _applyActiveSessionFromServer(String userId) async {
    final historyRepo = ref.read(emergencyHistoryRepositoryProvider);
    final activeSession = await historyRepo.fetchActiveSession(userId);

    if (activeSession != null) {
      final chatRepo = ref.read(emergencyChatRepositoryProvider);
      final participants = await chatRepo.fetchParticipants(activeSession.sessionId);
      final hasLiveChatRoom = participants.any((p) => p.role == 'owner');
      final hasJoinedContacts = participants.any(
        (p) => p.role == 'emergency_contact' || p.role == 'supporter',
      );
      var liveChatEnabled = hasLiveChatRoom || hasJoinedContacts;

      // Do not wipe live-chat flags when History tab refreshes the same session
      // right after declare — only the owner row exists until contacts join.
      final isSameSession =
          state.activeEmergencySessionId == activeSession.sessionId;
      if (isSameSession && state.enableLiveChat) {
        liveChatEnabled = true;
      }

      final includePlan = isSameSession && state.enableLiveChat
          ? state.liveChatIncludePlanContacts
          : liveChatEnabled && state.plan.contacts.isNotEmpty;
      final includeTemporary = isSameSession && state.enableLiveChat
          ? state.liveChatIncludeTemporaryContacts
          : liveChatEnabled && activeSession.temporaryContacts.isNotEmpty;

      state = state.copyWith(
        activeEmergencySessionId: activeSession.sessionId,
        selectedIncident: activeSession.incidentType,
        sendSms: activeSession.sendSms,
        sendEmail: activeSession.sendEmail,
        whoAreYouWith: activeSession.whoAreYouWith,
        currentSituation: activeSession.currentSituation,
        currentLocationAddress: activeSession.currentLocationAddress,
        temporaryContacts: activeSession.temporaryContacts,
        attachedMedia: activeSession.sessionPhotos,
        isEmergencyLive: true,
        historyEntries: activeSession.historyEntries,
        enableLiveChat: liveChatEnabled,
        liveChatIncludePlanContacts: includePlan,
        liveChatIncludeTemporaryContacts: includeTemporary,
      );
      if (activeSession.isTrackingEnabled) {
        final duration = activeSession.trackingDuration;
        Future.microtask(() {
          ref.read(locationTrackingProvider.notifier).restoreSessionTracking(
                duration: duration,
              );
        });
      }
      return;
    }

    // Do not clear a live session that was just declared locally while the
    // server fetch is still catching up — that race left History stuck on the
    // empty/past view until a full reload.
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

  void toggleLiveChat({required bool value}) {
    state = state.copyWith(
      enableLiveChat: value,
      liveChatIncludePlanContacts:
          value ? state.plan.contacts.isNotEmpty : false,
      liveChatIncludeTemporaryContacts:
          value ? state.temporaryContacts.isNotEmpty : false,
    );
  }

  void toggleLiveChatPlanContacts({required bool value}) {
    state = state.copyWith(liveChatIncludePlanContacts: value);
  }

  void toggleLiveChatTemporaryContacts({required bool value}) {
    state = state.copyWith(liveChatIncludeTemporaryContacts: value);
  }

  Future<String> _resolveOwnerDisplayName() async {
    final userId = await ref.read(currentUserIdProvider.future);
    String? accountName;
    if (userId != null) {
      try {
        accountName =
            (await ref.read(currentUserInfoNetworkProvider.future))?.name;
      } catch (_) {}
      if (accountName == null || accountName.trim().isEmpty) {
        try {
          accountName =
              (await ref.read(publicUserProvider(userId).future)).name;
        } catch (_) {}
      }
    }
    return resolveEmergencyOwnerDisplayName(
      state,
      accountDisplayName: accountName,
    );
  }

  Future<String> _resolveOwnerDisplayNameForStorage() async {
    final userId = await ref.read(currentUserIdProvider.future);
    String? accountName;
    if (userId != null) {
      try {
        accountName =
            (await ref.read(currentUserInfoNetworkProvider.future))?.name;
      } catch (_) {}
      if (accountName == null || accountName.trim().isEmpty) {
        try {
          accountName =
              (await ref.read(publicUserProvider(userId).future)).name;
        } catch (_) {}
      }
    }
    return resolveEmergencyOwnerDisplayNameForStorage(
          state,
          accountDisplayName: accountName,
        ) ??
        '';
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
    final includeInLiveChat = state.isEmergencyLive &&
        state.enableLiveChat &&
        contact.name.trim().isNotEmpty;

    state = state.copyWith(
      temporaryContacts: [...state.temporaryContacts, contact],
      liveChatIncludeTemporaryContacts: includeInLiveChat
          ? true
          : state.liveChatIncludeTemporaryContacts,
    );
  }

  void removeTemporaryContact({required EmergencyContact contact}) {
    state = state.copyWith(
      temporaryContacts:
          state.temporaryContacts.where((c) => c != contact).toList(),
    );
  }

  void addMedia({required MediaItem media}) {
    state = state.copyWith(
      attachedMedia: [...state.attachedMedia, media],
    );
  }

  void removeMedia({required MediaItem media}) {
    state = state.copyWith(
      attachedMedia:
          state.attachedMedia.where((m) => m.id != media.id).toList(),
    );
  }

  void setEmergencyLive({required bool value}) {
    state = state.copyWith(isEmergencyLive: value);
  }

  Future<bool> startEmergency({
    required String type,
    String? fullMessage,
    String? locationMessage,
    bool isTrackingEnabled = false,
    String trackingDuration = '1m',
  }) async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return false;

    debugLogFull('[EmergencyDeclare] Full declare payload (app state)', {
      'userId': userId.value,
      'incidentType': type,
      'sendSms': state.sendSms,
      'sendEmail': state.sendEmail,
      'isTrackingEnabled': isTrackingEnabled,
      'whoAreYouWith': state.whoAreYouWith,
      'currentSituation': state.currentSituation,
      'currentLocationAddress': state.currentLocationAddress,
      'fullMessage': fullMessage,
      'locationMessage': locationMessage,
      'attachedMediaCount': state.attachedMedia.length,
      'attachedMedia': state.attachedMedia
          .map(
            (m) => {
              'id': m.id,
              'name': m.name,
              'path': m.path,
              'type': m.type.name,
              'bytesLength': m.bytes?.length,
            },
          )
          .toList(),
      'contacts': state.plan.contacts
          .map(
            (c) => {
              'name': c.name,
              'phone': c.phone,
              'email': c.email,
              'relationship': c.relation,
            },
          )
          .toList(),
      'temporaryContactsCount': state.temporaryContacts.length,
      'plan': {
        'fullName': state.plan.fullName,
        'preferredName': state.plan.preferredName,
        'region': state.plan.region,
      },
    });

    final ownerName = await _resolveOwnerDisplayName();
    final ownerNameForStorage = await _resolveOwnerDisplayNameForStorage();

    final repo = ref.read(emergencyHistoryRepositoryProvider);
    final sessionId = await repo.startSession(
      userId.value,
      type,
      sendSms: state.sendSms,
      sendEmail: state.sendEmail,
      whoAreYouWith: state.whoAreYouWith,
      currentSituation: state.currentSituation,
      currentLocationAddress: state.currentLocationAddress,
      temporaryContacts: state.temporaryContacts,
      isTrackingEnabled: isTrackingEnabled,
      trackingDuration: trackingDuration,
      ownerDisplayName: ownerNameForStorage,
      liveChatInvitedContacts: state.enableLiveChat
          ? liveChatInvitedContactsPayload(state)
          : const [],
    );

    if (sessionId == null) {
      debugPrint(
        '[EmergencyDeclare] FAILED: could not create emergency session. '
        'If you recently updated the app, run the Supabase migrations for '
        'emergency_sessions (send_sms, send_email, who_are_you_with, etc.).',
      );
      return false;
    }

    var storedOwnerName = ownerNameForStorage;
    if (storedOwnerName.isEmpty) {
      final retry = await _resolveOwnerDisplayNameForStorage();
      if (retry.isNotEmpty) {
        storedOwnerName = retry;
        await repo.updateOwnerDisplayName(sessionId, retry);
      }
    }
    final liveChatOwnerName =
        storedOwnerName.isNotEmpty ? storedOwnerName : ownerName;

    final notificationMessage = fullMessage ??
        "Who: ${state.whoAreYouWith}\nSituation: ${state.currentSituation}";

    List<EmergencyContact> liveChatContactsForNotify = const [];
    if (state.enableLiveChat && hasLiveChatContactSelection(state)) {
      final userAuth = await ref.read(UserAuthNotifierProvider.future);
      if (userAuth != null) {
        liveChatContactsForNotify = selectedLiveChatContacts(state);
        final liveChatResult = await setupEmergencyContactLiveChat(
          ref: ref,
          userAuth: userAuth,
          sessionId: sessionId,
          ownerId: userId.value,
          ownerName: liveChatOwnerName,
          incidentType: type,
          contacts: liveChatContactsForNotify,
          isNewRoom: true,
        );
        debugPrint(
          '[EmergencyDeclare] Live chat ready; sample invite URL: '
          '${liveChatContactsForNotify.isEmpty ? liveChatInviteWebUrl(sessionId) : liveChatInviteWebUrl(sessionId, contactName: emergencyInviteContactName(liveChatContactsForNotify.first))} '
          '(base: ${liveChatResult.inviteUrl})',
        );
      }
    }

    final includeLiveChatLink =
        shouldIncludeLiveChatLinkInNotifications(state);

    // Content-aware claim: new contacts, and/or missing chat/location links.
    final alertContacts = emergencyAlertContacts(state);
    final dispatch = await repo.prepareEmergencyAlertDispatch(
      sessionId: sessionId,
      alertContacts: alertContacts,
      liveChatContacts: liveChatContactsForNotify,
      liveChatEnabled: includeLiveChatLink,
      liveLocationEnabled: isTrackingEnabled,
    );

    // Add a log with the SIMPLE string for Supabase (after room setup so
    // webhook-triggered SMS can include the live chat link).
    await repo.addEmergencyUpdate(
      userId.value,
      sessionId,
      'STARTED',
      message: "Broadcasted emergency with complete plan",
    );

    // 2. Prepare any attached photos FIRST to get public URLs for the initial alert
    final List<String> imageUrls = [];
    if (state.attachedMedia.isNotEmpty) {
      for (final media in state.attachedMedia) {
        final publicUrl = await _uploadAttachmentIfNeeded(
          repo: repo,
          userId: userId.value,
          sessionId: sessionId,
          media: media,
        );
        if (publicUrl != null) {
          imageUrls.add(publicUrl);
        }
      }
    }

    // 3. Trigger Notifications with the FULL message AND public image URLs
    final notificationPayload = {
      'senderName': ownerName,
      'incidentType': type,
      'logType': 'STARTED',
      'message':
          "$notificationMessage${locationMessage != null ? "\n$locationMessage" : ""}",
      'trackingUrl': emergencyTrackingUrl(sessionId),
      'imageUrls': imageUrls,
      'showTrackingUrl': dispatch.showTrackingUrl,
      'sendSms': state.sendSms,
      'sendEmail': state.sendEmail,
      'contactsCount': dispatch.recipientPlans.length,
      'claimedFrom': alertContacts.length,
      'chatLinkRecipients': dispatch.liveChatRecipients.length,
    };
    debugLogFull(
      '[EmergencyDeclare] Notification payload (Twilio/SendGrid)',
      notificationPayload,
    );

    await _deliverEmergencyAlertDispatch(
      repo: repo,
      sessionId: sessionId,
      dispatch: dispatch,
      ownerName: ownerName,
      incidentType: type,
      logType: 'STARTED',
      logLabel: 'EmergencyDeclare',
      liveLocationEnabled: isTrackingEnabled,
      message:
          "$notificationMessage${locationMessage != null ? "\n$locationMessage" : ""}",
      imageUrls: imageUrls,
      liveChatSessionId: dispatch.recipientPlans
              .any((plan) => plan.includeLiveChatLink)
          ? sessionId
          : null,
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

    final sessionPhotos = await repo.fetchSessionAttachmentMedia(sessionId);

    state = state.copyWith(
      isEmergencyLive: true,
      activeEmergencySessionId: sessionId,
      selectedIncident: type,
      attachedMedia: sessionPhotos,
      historyEntries: [...newEntries, ...state.historyEntries],
    );
    return true;
  }

  bool _isLocalMedia(MediaItem media) {
    if (media.bytes != null && media.bytes!.isNotEmpty) return true;
    if (media.path.isEmpty) return false;
    return media.path.startsWith('/') || media.path.contains(':\\');
  }

  Future<String?> _uploadAttachmentIfNeeded({
    required EmergencyHistoryRepository repo,
    required String userId,
    required String sessionId,
    required MediaItem media,
  }) async {
    if (!_isLocalMedia(media)) {
      final client = ref.read(supabaseClientProvider).valueOrNull;
      if (client == null || media.path.isEmpty) return null;
      return client.storage.from('emergency_media').getPublicUrl(media.path);
    }

    return repo.addEmergencyUpdate(
      userId,
      sessionId,
      'ATTACHMENT',
      image: media,
    );
  }

  Future<void> _deliverEmergencyAlertDispatch({
    required EmergencyHistoryRepository repo,
    required String sessionId,
    required EmergencyAlertDispatch dispatch,
    required String ownerName,
    required String incidentType,
    required String logType,
    required String logLabel,
    required bool liveLocationEnabled,
    String? message,
    List<String>? imageUrls,
    String? liveChatSessionId,
  }) async {
    if (dispatch.isEmpty) {
      debugPrint(
        '[$logLabel] Skipping SMS/email: no contacts need this alert',
      );
      return;
    }

    final sent = await EmergencyNotificationService.sendEmergencyAlert(
      senderName: ownerName,
      incidentType: incidentType,
      logType: logType,
      message: message,
      trackingUrl: emergencyTrackingUrl(sessionId),
      recipientPlans: dispatch.recipientPlans,
      imageUrls: imageUrls,
      sendSms: state.sendSms,
      sendEmail: state.sendEmail,
      liveChatSessionId: liveChatSessionId,
    );
    if (sent) {
      await repo.persistAlertReceiptsAfterDispatch(
        sessionId: sessionId,
        dispatch: dispatch,
        liveLocationEnabled: liveLocationEnabled,
      );
    } else {
      debugPrint(
        '[$logLabel] Alert delivery failed — receipts not updated',
      );
    }
  }

  Future<void> markEmergencySafe() async {
    final userId = await ref.read(currentUserIdProvider.future);
    final sessionId = state.activeEmergencySessionId;
    if (userId == null || sessionId == null) return;

    final repo = ref.read(emergencyHistoryRepositoryProvider);
    await repo.markSessionSafe(userId.value, sessionId);

    final ownerName = await _resolveOwnerDisplayName();
    await ref.read(emergencyChatRepositoryProvider).sendSystemMessage(
          sessionId: sessionId,
          senderId: userId.value,
          body:
              '$ownerName marked the emergency as safe. This chat is now closed.',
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
    _resetDeclareFormForNewSession();
  }

  /// Clears declare-emergency fields after a session ends so the next
  /// declaration starts fresh (not prefilled from the resolved session).
  void _resetDeclareFormForNewSession() {
    state = state.copyWith(
      whoAreYouWith: '',
      currentSituation: '',
      currentLocationAddress: 'Unknown',
      temporaryContacts: [],
      attachedMedia: [],
      sendSms: true,
      sendEmail: true,
      selectedIncident: '',
      enableLiveChat: false,
      liveChatIncludePlanContacts: false,
      liveChatIncludeTemporaryContacts: false,
    );
    Future.microtask(
      () => ref.read(locationTrackingProvider.notifier).resetForNewEmergency(),
    );
  }

  /// Keeps the history tab in sync when periodic LOCATION logs are written.
  void appendLocationHistoryEntry({required String message}) {
    if (!state.isEmergencyLive) return;

    final incidentType =
        state.selectedIncident.isEmpty ? 'Unknown' : state.selectedIncident;
    final entry = HistoryLogEntry(
      type: incidentType,
      timestamp: DateTime.now(),
      updateMessage: message,
    );
    state = state.copyWith(
      historyEntries: [entry, ...state.historyEntries],
    );
  }

  Future<void> addEmergencyUpdate(
      {String? message,
      MediaItem? image,
      bool isTrackingEnabled = false}) async {
    if (message == null && image == null) return;

    final userId = await ref.read(currentUserIdProvider.future);
    final sessionId = state.activeEmergencySessionId;
    if (userId == null || sessionId == null) return;

    final repo = ref.read(emergencyHistoryRepositoryProvider);
    final trackingDuration = ref.read(locationTrackingProvider).selectedDuration;

    final previousLiveLocationEnabled =
        await repo.fetchSessionTrackingEnabled(sessionId);

    final previouslyInvited =
        await repo.fetchLiveChatInvitedContacts(sessionId);
    final allLiveChatContacts = selectedLiveChatContacts(state);
    final newLiveChatContacts = newlyAddedLiveChatContacts(
      current: allLiveChatContacts,
      previouslyInvited: previouslyInvited,
    );
    final invitedPayload = state.enableLiveChat
        ? mergeStoredLiveChatInvitedContacts(
            previouslyInvited: previouslyInvited,
            currentSelection: liveChatInvitedContactsPayload(state),
            additionalContacts: newLiveChatContacts,
          )
        : previouslyInvited;

    await repo.updateActiveSessionDetails(
      sessionId,
      sendSms: state.sendSms,
      sendEmail: state.sendEmail,
      whoAreYouWith: state.whoAreYouWith,
      currentSituation: state.currentSituation,
      currentLocationAddress: state.currentLocationAddress,
      temporaryContacts: state.temporaryContacts,
      isTrackingEnabled: isTrackingEnabled,
      trackingDuration: trackingDuration,
      liveChatInvitedContacts: invitedPayload,
    );

    final liveChatEnabled = shouldIncludeLiveChatLinkInNotifications(state);
    final dispatch = await repo.prepareEmergencyAlertDispatch(
      sessionId: sessionId,
      alertContacts: emergencyAlertContacts(state),
      liveChatContacts:
          liveChatEnabled ? allLiveChatContacts : const <EmergencyContact>[],
      liveChatEnabled: liveChatEnabled,
      liveLocationEnabled: isTrackingEnabled,
      previousLiveLocationEnabled: previousLiveLocationEnabled,
    );

    final publicUrl = await repo.addEmergencyUpdate(
      userId.value,
      sessionId,
      'UPDATE',
      message: message,
      image: image,
    );

    final ownerName = await _resolveOwnerDisplayName();
    final incidentType =
        state.selectedIncident.isEmpty ? 'Unknown' : state.selectedIncident;

    String? liveChatSessionIdForNotify;
    if (liveChatEnabled && dispatch.liveChatRecipients.isNotEmpty) {
      final userAuth = await ref.read(UserAuthNotifierProvider.future);
      if (userAuth != null) {
        final chatRepo = ref.read(emergencyChatRepositoryProvider);
        final existingParticipants = await chatRepo.fetchParticipants(sessionId);
        final isNewRoom = existingParticipants.isEmpty ||
            existingParticipants.every((p) => p.role == 'owner');
        final contactsToInviteChat =
            isNewRoom ? allLiveChatContacts : newLiveChatContacts;

        if (contactsToInviteChat.isNotEmpty || isNewRoom) {
          await setupEmergencyContactLiveChat(
            ref: ref,
            userAuth: userAuth,
            sessionId: sessionId,
            ownerId: userId.value,
            ownerName: ownerName,
            incidentType: incidentType,
            contacts: contactsToInviteChat,
            isNewRoom: isNewRoom,
          );
        }
        liveChatSessionIdForNotify = sessionId;
      }
    }

    await _deliverEmergencyAlertDispatch(
      repo: repo,
      sessionId: sessionId,
      dispatch: dispatch,
      ownerName: ownerName,
      incidentType: incidentType,
      logType: 'UPDATE',
      logLabel: 'EmergencyUpdate',
      liveLocationEnabled: isTrackingEnabled,
      message: message ?? (image != null ? 'Shared a photo' : null),
      imageUrls: publicUrl != null ? [publicUrl] : null,
      liveChatSessionId: liveChatSessionIdForNotify,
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

  Future<bool> broadcastLiveUpdate({
    required String type,
    required String fullMessage,
    bool isTrackingEnabled = false,
    String trackingDuration = '1m',
  }) async {
    final userId = await ref.read(currentUserIdProvider.future);
    final sessionId = state.activeEmergencySessionId;
    if (userId == null || sessionId == null) return false;

    final repo = ref.read(emergencyHistoryRepositoryProvider);

    // Capture tracking state BEFORE this update writes the new flag.
    final previousLiveLocationEnabled =
        await repo.fetchSessionTrackingEnabled(sessionId);

    // Same emergency session — only append newly selected live-chat members.
    final previouslyInvited =
        await repo.fetchLiveChatInvitedContacts(sessionId);
    final allLiveChatContacts = selectedLiveChatContacts(state);
    final newLiveChatContacts = newlyAddedLiveChatContacts(
      current: allLiveChatContacts,
      previouslyInvited: previouslyInvited,
    );
    final invitedPayload = state.enableLiveChat
        ? mergeStoredLiveChatInvitedContacts(
            previouslyInvited: previouslyInvited,
            currentSelection: liveChatInvitedContactsPayload(state),
            additionalContacts: newLiveChatContacts,
          )
        : previouslyInvited;

    // Persist temporary contacts before claiming/notifying so new recipients
    // are stored even if invitation delivery fails later.
    await repo.updateActiveSessionDetails(
      sessionId,
      sendSms: state.sendSms,
      sendEmail: state.sendEmail,
      whoAreYouWith: state.whoAreYouWith,
      currentSituation: state.currentSituation,
      currentLocationAddress: state.currentLocationAddress,
      temporaryContacts: state.temporaryContacts,
      isTrackingEnabled: isTrackingEnabled,
      trackingDuration: trackingDuration,
      liveChatInvitedContacts: invitedPayload,
    );

    // Only SMS/email contacts who need new content this session
    // (new contacts, and/or newly enabled live chat / live location links).
    final liveChatEnabled = state.enableLiveChat &&
        hasLiveChatContactSelection(state);
    final dispatch = await repo.prepareEmergencyAlertDispatch(
      sessionId: sessionId,
      alertContacts: emergencyAlertContacts(state),
      liveChatContacts:
          liveChatEnabled ? allLiveChatContacts : const <EmergencyContact>[],
      liveChatEnabled: liveChatEnabled,
      liveLocationEnabled: isTrackingEnabled,
      previousLiveLocationEnabled: previousLiveLocationEnabled,
    );

    // Log after claim so webhook skips already-covered content.
    await repo.addEmergencyUpdate(
      userId.value,
      sessionId,
      'UPDATE',
      message: "Manual broadcast with latest situation/context",
    );

    final ownerName = await _resolveOwnerDisplayName();

    String? liveChatSessionIdForNotify;
    if (liveChatEnabled) {
      final userAuth = await ref.read(UserAuthNotifierProvider.future);
      if (userAuth != null) {
        final chatRepo = ref.read(emergencyChatRepositoryProvider);
        final existingParticipants = await chatRepo.fetchParticipants(sessionId);
        final isNewRoom = existingParticipants.isEmpty ||
            existingParticipants.every((p) => p.role == 'owner');

        // First time enabling chat on an update → invite everyone once.
        // Later updates → only invite newly added members; prior links stay valid.
        final contactsToInviteChat =
            isNewRoom ? allLiveChatContacts : newLiveChatContacts;

        if (contactsToInviteChat.isNotEmpty || isNewRoom) {
          await setupEmergencyContactLiveChat(
            ref: ref,
            userAuth: userAuth,
            sessionId: sessionId,
            ownerId: userId.value,
            ownerName: ownerName,
            incidentType: type,
            contacts: contactsToInviteChat,
            isNewRoom: isNewRoom,
          );
        }

        if (dispatch.liveChatRecipients.isNotEmpty) {
          liveChatSessionIdForNotify = sessionId;
        }
      }
    }

    // 2. Prepare any attached photos FIRST to get public URLs
    final List<String> imageUrls = [];
    if (state.attachedMedia.isNotEmpty) {
      for (final media in state.attachedMedia) {
        final publicUrl = await _uploadAttachmentIfNeeded(
          repo: repo,
          userId: userId.value,
          sessionId: sessionId,
          media: media,
        );
        if (publicUrl != null) {
          imageUrls.add(publicUrl);
        }
      }
    }

    // 3. SMS/email for contacts that need new/missing content.
    debugPrint(
      '[EmergencyBroadcast] Alert recipients: ${dispatch.recipientPlans.length} '
      '(chat links=${dispatch.liveChatRecipients.length}, '
      'tracking=${dispatch.showTrackingUrl})',
    );

    await _deliverEmergencyAlertDispatch(
      repo: repo,
      sessionId: sessionId,
      dispatch: dispatch,
      ownerName: ownerName,
      incidentType: type,
      logType: 'UPDATE',
      logLabel: 'EmergencyBroadcast',
      liveLocationEnabled: isTrackingEnabled,
      message: fullMessage,
      imageUrls: imageUrls,
      liveChatSessionId: liveChatSessionIdForNotify,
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

    final sessionPhotos = await repo.fetchSessionAttachmentMedia(sessionId);

    state = state.copyWith(
      attachedMedia: sessionPhotos,
      historyEntries: [...newEntries, ...state.historyEntries],
    );
    return true;
  }
}

final emergencyPlanStateProvider =
    NotifierProvider<EmergencyPlanState, EmergencyPlanUIState>(
  EmergencyPlanState.new,
);
