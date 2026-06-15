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

  @override
  LocationTrackingState build() {
    // Watch the global emergency state to auto-stop tracking when marked safe
    ref.listen(emergencyPlanStateProvider.select((s) => s.isEmergencyLive), (previous, next) {
      if (previous == true && next == false && state.isTracking) {
        debugPrint('[LocationProvider] Global emergency marked safe. Auto-stopping GPS tracking.');
        stopTracking();
      }
    });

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
    if (state.isTracking) return;

    debugPrint('[LocationProvider] Attempting to start tracking...');
    
    final hasPermission = await LocationService.handlePermission();
    if (!hasPermission) {
      state = state.copyWith(
        errorMessage: 'Permissions not granted.',
        isTracking: false,
      );
      return;
    }

    try {
      // 1. Get initial high-accuracy position immediately
      final initialPosition = await LocationService.getCurrentPosition();
      
      // 2. Start accurate background stream
      _positionSubscription = LocationService.getPositionStream(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ).listen((Position position) {
        state = state.copyWith(lastPosition: position);
        debugPrint('[LocationProvider] Live Update: ${position.latitude}, ${position.longitude}');
        
        // Push to Supabase if emergency is live and 5s have passed
        final isEmergencyLive = ref.read(emergencyPlanStateProvider).isEmergencyLive;
        final sessionId = ref.read(emergencyPlanStateProvider).activeEmergencySessionId;
        
        if (isEmergencyLive && sessionId != null) {
          final now = DateTime.now();
          if (_lastLogTime == null || now.difference(_lastLogTime!) >= const Duration(seconds: 15)) {
            _lastLogTime = now;
            _sendLogToBackend(sessionId, position);
          }
        }
      });

      state = state.copyWith(
        isTracking: true,
        lastPosition: initialPosition,
        errorMessage: null,
      );
      _restartTrackingTimer();

      // 4. Update address if available
      if (initialPosition != null) {
        final address = await LocationService.getAddressFromLatLng(
          initialPosition.latitude,
          initialPosition.longitude,
        );
        if (address != null) {
          ref.read(emergencyPlanStateProvider.notifier).updateCurrentLocationAddress(address: address);
        }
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
  }

  Future<void> _sendLogToBackend(String sessionId, Position position) async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId == null) return;

    final locationString = "${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}";
    
    // We use the same repository as the emergency plan
    final repo = ref.read(emergencyHistoryRepositoryProvider);
    await repo.addEmergencyUpdate(
      userId.value, 
      sessionId, 
      'LOCATION', 
      message: "https://www.google.com/maps?q=${position.latitude},${position.longitude} ($locationString)",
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
