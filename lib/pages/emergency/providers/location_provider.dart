import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:peer_support_mlmv/logic/location_service.dart';
import 'package:peer_support_mlmv/pages/emergency/providers/emergency_plan_provider.dart';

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
    
    // If tracking is live, we might want to restart the timer with new duration 
    // or just let it be. For now, we'll let existing tracking finish or stop it if they change.
    if (state.isTracking) {
      stopTracking();
    }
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
        // This is the point where we would send the location to a backend
        // e.g., _sendToBackend(position);
      });

      // 3. Set timer for auto-stop
      final duration = _parseDuration(state.selectedDuration);
      final endTime = DateTime.now().add(duration);
      _trackingTimer = Timer(duration, () {
        debugPrint('[LocationProvider] Auto-stop timer reached for ${state.selectedDuration}');
        stopTracking();
      });

      state = state.copyWith(
        isTracking: true,
        lastPosition: initialPosition,
        errorMessage: null,
        trackingEndTime: endTime,
      );
      
      debugPrint('[LocationProvider] Tracking started for ${state.selectedDuration}. End time: $endTime');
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

  void _stopTrackingInternal() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _trackingTimer?.cancel();
    _trackingTimer = null;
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
