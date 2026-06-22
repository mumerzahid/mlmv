import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  /// Request permissions and return whether they were granted
  static Future<bool> handlePermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('[GPS] Location services are disabled.');
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('[GPS] Location permissions are denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('[GPS] Location permissions are permanently denied.');
      return false;
    }

    debugPrint('[GPS] Location permissions granted: $permission');
    return true;
  }

  /// Get the current position of the device.
  /// Falls back to last known position on mobile if current fetch fails.
  static Future<Position?> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: _currentPositionSettings(accuracy: accuracy),
      );
      debugPrint('[GPS] Current position fetched: ${position.latitude}, ${position.longitude} (Accuracy: ${position.accuracy})');
      return position;
    } catch (e) {
      debugPrint('[GPS] Error fetching current position: $e.');
      if (kIsWeb) {
        return null;
      }
      debugPrint('[GPS] Falling back to last known location.');
      return await Geolocator.getLastKnownPosition();
    }
  }

  static LocationSettings _currentPositionSettings({
    required LocationAccuracy accuracy,
  }) {
    if (kIsWeb) {
      return WebSettings(
        accuracy: accuracy,
        maximumAge: Duration.zero,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: accuracy,
        distanceFilter: 10,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return AppleSettings(
        accuracy: accuracy,
        distanceFilter: 10,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
      );
    }
    return LocationSettings(accuracy: accuracy, distanceFilter: 10);
  }

  /// Logic for persistent background tracking during emergency.
  /// For Android, this utilizes the foreground service support in geolocator.
  static Stream<Position> getPositionStream({
    required LocationAccuracy accuracy,
    required int distanceFilter,
  }) {
    final LocationSettings locationSettings;
    if (kIsWeb) {
      // Browsers do not emit watchPosition updates when stationary; use no
      // distance filter so periodic refreshes still reach the stream.
      locationSettings = WebSettings(
        accuracy: accuracy,
        distanceFilter: 0,
        maximumAge: const Duration(seconds: 5),
      );
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      locationSettings = AndroidSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        forceLocationManager: true,
        intervalDuration: const Duration(seconds: 10),
        // Ensures the notification is visible for background stability
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationText: "Live tracking is active for your safety.",
          notificationTitle: "Emergency Live Tracking",
          enableWakeLock: true,
        ),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS) {
      locationSettings = AppleSettings(
        accuracy: accuracy,
        activityType: ActivityType.fitness,
        distanceFilter: distanceFilter,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
      );
    } else {
      locationSettings = LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      );
    }

    return Geolocator.getPositionStream(locationSettings: locationSettings).handleError((Object error) {
      debugPrint('[GPS] Stream Error: $error');
    });
  }

  /// Convert coordinates to a readable address
  static Future<String?> getAddressFromLatLng(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        // Format: Name, Street, Sublocality, Locality, PostalCode, Country
        final parts = [
          if (place.name != null && place.name!.isNotEmpty) place.name,
          if (place.street != null && place.street!.isNotEmpty && place.street != place.name) place.street,
          if (place.subLocality != null && place.subLocality!.isNotEmpty) place.subLocality,
          if (place.locality != null && place.locality!.isNotEmpty) place.locality,
          if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) place.administrativeArea,
          if (place.country != null && place.country!.isNotEmpty) place.country,
        ];
        return parts.join(', ');
      }
    } catch (e) {
      debugPrint('[GPS] Reverse geocoding error: $e');
    }
    return null;
  }
}
