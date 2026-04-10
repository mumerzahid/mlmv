import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/model/history_log_entry.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_repository_provider.dart';
import 'package:peer_support_mlmv/state/auth.dart';
import 'package:peer_support_mlmv/state/media_service.dart';

part 'emergency_plan_provider.freezed.dart';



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
    @Default([]) List<HistoryLogEntry> historyEntries,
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

    final repo = ref.read(emergencyPlanRepositoryProvider);
    
    // Help debug: Print current local state to console
    await repo.debugPrintBox();


    // 1. Load from Hive for immediate UI update
    final localPlan = await repo.loadFromLocal(userId.value);
    if (localPlan != null) {
      state = state.copyWith(
        plan: localPlan,
        isInitialLoading: false,
      );
    } else {
      state = state.copyWith(isInitialLoading: false);
    }


    // 2. Fetch from Supabase in background
    final remotePlan = await repo.fetchFromRemote(userId.value);
    if (remotePlan != null) {
      state = state.copyWith(plan: remotePlan);
      // Also update local cache
      await repo.saveToLocal(userId.value, remotePlan);
    }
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
      plan: state.plan.copyWith(
        selectedIncident: state.plan.selectedIncident == incident ? '' : incident,
      ),
    );
    _autoSave();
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

  void startEmergency({required String type}) {
    final entry = HistoryLogEntry(
      type: type,
      timestamp: DateTime.now(),
      isMarkedSafe: false,
    );
    state = state.copyWith(
      isEmergencyLive: true,
      historyEntries: [entry, ...state.historyEntries],
    );
  }

  void markEmergencySafe() {
    final currentIncidentType = state.plan.selectedIncident;
    final entry = HistoryLogEntry(
      type: currentIncidentType,
      timestamp: DateTime.now(),
      isMarkedSafe: true,
    );
    state = state.copyWith(
      isEmergencyLive: false,
      historyEntries: [entry, ...state.historyEntries],
    );
  }

  void addEmergencyUpdate({String? message, MediaItem? image}) {
    if (message == null && image == null) return;
    
    final currentIncidentType = state.plan.selectedIncident;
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
}

final emergencyPlanStateProvider =
    NotifierProvider<EmergencyPlanState, EmergencyPlanUIState>(
  EmergencyPlanState.new,
);



