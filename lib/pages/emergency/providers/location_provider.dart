import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/logic/location_service.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';
import 'package:peer_support_mlmv/state/auth.dart';

/// Represents the state of location tracking
class LocationTrackingState {
  final bool isTracking;
  final Position? lastPosition;
  final String? errorMessage;
  final String selectedDuration;
  final DateTime? trackingEndTime;

  LocationTrackingState({
    required this.isTracking,
    this.lastPosition,
    this.errorMessage,
    required this.selectedDuration,
    this.trackingEndTime,
  });

  LocationTrackingState copyWith({
    bool? isTracking,
    Position? lastPosition,
    String? errorMessage,
    String? selectedDuration,
    DateTime? trackingEndTime,
  }) {
    return LocationTrackingState(
      isTracking: isTracking ?? this.isTracking,
      lastPosition: lastPosition ?? this.lastPosition,
      errorMessage: errorMessage ?? this.errorMessage,
      selectedDuration: selectedDuration ?? this.selectedDuration,
      trackingEndTime: trackingEndTime ?? this.trackingEndTime,
    );
  }
}

final locationTrackingProvider =
    NotifierProvider<LocationTrackingNotifier, LocationTrackingState>(
        LocationTrackingNotifier.new,);

class LocationTrackingNotifier extends Notifier<LocationTrackingState> {
  StreamSubscription<Position>? _positionSubscription;
  Timer? _trackingTimer;
  DateTime? _lastLogTime;
  DateTime? _lastPositionUiUpdate;
  bool _isStarting = false;

  @override
  LocationTrackingState build() {
    ref.listen(
      emergencyPlanStateProvider.select(
        (s) => (s.isEmergencyLive, s.activeEmergencySessionId),
      ),
      (previous, next) {
        final wasLive = previous?.$1 ?? false;
        final isLive = next.$1;
        final sessionId = next.$2;

        if (!wasLive && isLive && sessionId != null && state.isTracking) {
          debugPrint(
            '[LocationProvider] Emergency went live. Flushing current location.',
          );
          _flushLocationToBackend(sessionId);
        }

        if (wasLive && !isLive) {
          debugPrint(
            '[LocationProvider] Emergency no longer live. Resetting GPS for new declare.',
          );
          resetForNewEmergency();
        }
      },
    );

    ref.onDispose(() {
      _stopTrackingInternal();
    });

    return LocationTrackingState(
      isTracking: false,
      selectedDuration: '1m',
    );
  }

  void setDuration(String duration) {
    if (state.selectedDuration == duration) return;
    debugPrint('[LocationProvider] Selected duration changed to: $duration');
    state = state.copyWith(selectedDuration: duration);

   /// Added this portion for the timer to restart when the duration is changed
    if (state.isTracking) {
      _restartTrackingTimer();
    }
  }

  void _restartTrackingTimer() {
    _trackingTimer?.cancel();
    final duration = _parseDuration(state.selectedDuration);
    final endTime = DateTime.now().add(duration);
    _trackingTimer = Timer(duration, () {
      debugPrint(
        '[LocationProvider] Auto-stop timer reached for ${state.selectedDuration}',
      );
      stopTracking();
    });
    state = state.copyWith(trackingEndTime: endTime);
    debugPrint(
      '[LocationProvider] Tracking timer restarted for ${state.selectedDuration}. End time: $endTime',
    );
    /// Added for the duration is turned off when changed from the UI
  }

  Future<void> startTracking() async {
    if (state.isTracking || _isStarting) return;

    _isStarting = true;
    debugPrint('[LocationProvider] Attempting to start tracking...');
    
    try {
      final hasPermission = await LocationService.handlePermission();
      if (!hasPermission) {
        state = state.copyWith(
          errorMessage: kIsWeb
              ? 'Location permission denied. Allow location access in your browser.'
              : 'Permissions not granted.',
          isTracking: false,
        );
        return;
      }

      // 1. Get initial high-accuracy position immediately
      final initialPosition = await LocationService.getCurrentPosition();
      if (initialPosition == null) {
        state = state.copyWith(
          isTracking: false,
          errorMessage: kIsWeb
              ? 'Could not get your location. Check browser location permission.'
              : 'Could not get your location.',
        );
        return;
      }

      // 2. Start accurate background stream
      _positionSubscription = LocationService.getPositionStream(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ).listen((Position position) {
        final now = DateTime.now();
        if (_lastPositionUiUpdate == null ||
            now.difference(_lastPositionUiUpdate!) >=
                const Duration(seconds: 2)) {
          _lastPositionUiUpdate = now;
          state = state.copyWith(lastPosition: position);
        }
        debugPrint('[LocationProvider] Live Update: ${position.latitude}, ${position.longitude}');
        
        // Push to Supabase if emergency is live and 15s have passed
        final isEmergencyLive = ref.read(emergencyPlanStateProvider).isEmergencyLive;
        final sessionId = ref.read(emergencyPlanStateProvider).activeEmergencySessionId;
        
        if (isEmergencyLive && sessionId != null) {
          if (_lastLogTime == null || now.difference(_lastLogTime!) >= const Duration(seconds: 15)) {
            _lastLogTime = now;
            _sendLogToBackend(sessionId, position);
          }
        }
      });

      _lastPositionUiUpdate = DateTime.now();
      state = state.copyWith(
        isTracking: true,
        lastPosition: initialPosition,
        errorMessage: null,
      );
      _restartTrackingTimer();

      final emergency = ref.read(emergencyPlanStateProvider);
      if (emergency.isEmergencyLive && emergency.activeEmergencySessionId != null) {
        await _flushLocationToBackend(emergency.activeEmergencySessionId!);
      }

      // 4. Update address if available
      final address = await LocationService.getAddressFromLatLng(
        initialPosition.latitude,
        initialPosition.longitude,
      );
      if (address != null) {
        ref.read(emergencyPlanStateProvider.notifier).updateCurrentLocationAddress(address: address);
      }
      
      debugPrint(
        '[LocationProvider] Tracking started for ${state.selectedDuration}. End time: ${state.trackingEndTime}',
      );
    } catch (e) {
      debugPrint('[LocationProvider] Critical error starting tracking: $e');
      state = state.copyWith(
        isTracking: false,
        errorMessage: e.toString(),
      );
    } finally {
      _isStarting = false;
    }
  }

  void stopTracking() {
    debugPrint('[LocationProvider] Manually stopping tracking.');
    _stopTrackingInternal();
    state = state.copyWith(
      isTracking: false,
      trackingEndTime: null,
    );
  }

  /// Resets GPS UI to defaults when an emergency ends or a new declare starts.
  void resetForNewEmergency() {
    debugPrint('[LocationProvider] Resetting GPS state for new emergency.');
    _stopTrackingInternal();
    state = LocationTrackingState(
      isTracking: false,
      selectedDuration: '1m',
      lastPosition: null,
      errorMessage: null,
      trackingEndTime: null,
    );
  }

  /// Restores GPS tracking for a live session after app restart.
  Future<void> restoreSessionTracking({required String duration}) async {
    setDuration(duration);
    if (!state.isTracking) {
      await startTracking();
    }
  }

  /// One-time fetch for initial location and address
  Future<void> fetchInitialLocation() async {
    debugPrint('[LocationProvider] Fetching initial location...');
    final hasPermission = await LocationService.handlePermission();
    if (!hasPermission) return;

    try {
      final position = await LocationService.getCurrentPosition();
      if (position != null) {
        state = state.copyWith(lastPosition: position);
        final address = await LocationService.getAddressFromLatLng(
          position.latitude,
          position.longitude,
        );
        if (address != null) {
          ref.read(emergencyPlanStateProvider.notifier).updateCurrentLocationAddress(address: address);
        }
      }
    } catch (e) {
      debugPrint('[LocationProvider] Error fetching initial location: $e');
    }
  }

  void _stopTrackingInternal() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _trackingTimer?.cancel();
    _trackingTimer = null;
    _lastLogTime = null;
    _lastPositionUiUpdate = null;
    _isStarting = false;
  }

  Future<void> _flushLocationToBackend(String sessionId) async {
    var position = state.lastPosition;
    position ??= await LocationService.getCurrentPosition();
    if (position == null) return;

    state = state.copyWith(lastPosition: position);
    _lastLogTime = DateTime.now();
    await _sendLogToBackend(sessionId, position);
  }

  Future<void> _sendLogToBackend(String sessionId, Position position) async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return;

    final locationString =
        '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
    final locationMessage =
        'https://www.google.com/maps?q=${position.latitude},${position.longitude} ($locationString)';

    // We use the same repository as the emergency plan
    final repo = ref.read(emergencyHistoryRepositoryProvider);
    await repo.addEmergencyUpdate(
      userId.value,
      sessionId,
      'LOCATION',
      message: locationMessage,
    );

    ref.read(emergencyPlanStateProvider.notifier).appendLocationHistoryEntry(
          message: locationMessage,
        );
  }

  Duration _parseDuration(String d) {
    switch (d) {
      case '1m': return const Duration(minutes: 1);
      case '5m': return const Duration(minutes: 5);
      case '10m': return const Duration(minutes: 10);
      case '1h': return const Duration(hours: 1);
      case '4h': return const Duration(hours: 4);
      default: return const Duration(minutes: 1);
    }
  }
}
