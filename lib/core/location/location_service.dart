import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';

import '../../demo/models/demo_business.dart' show GeoPoint;

/// Why the user's position is or is not available.
enum LocationStatus {
  /// Position found.
  available,

  /// The user declined (or previously blocked) location permission.
  denied,

  /// Location services are off, unsupported, timed out or failed.
  unavailable,
}

@immutable
class LocationResult {
  const LocationResult.available(GeoPoint this.position)
    : status = LocationStatus.available;
  const LocationResult.denied()
    : status = LocationStatus.denied,
      position = null;
  const LocationResult.unavailable()
    : status = LocationStatus.unavailable,
      position = null;

  final LocationStatus status;
  final GeoPoint? position;
}

/// Source of the device position. Injected so tests and the demo never
/// depend on a real GPS fix.
abstract interface class LocationService {
  /// Asks for permission if needed and returns the current position.
  /// Never throws: failures become [LocationStatus.unavailable].
  Future<LocationResult> currentLocation();
}

/// Device location through `geolocator` (Android, iOS, web, Windows).
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService({
    this.timeLimit = const Duration(seconds: 10),
  });

  final Duration timeLimit;

  @override
  Future<LocationResult> currentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.unavailable();
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult.denied();
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: timeLimit,
        ),
      );
      return LocationResult.available(
        GeoPoint(position.latitude, position.longitude),
      );
    } on Object {
      // Timeout, unsupported platform, plugin error: degrade gracefully.
      return const LocationResult.unavailable();
    }
  }
}

/// Requests the location at most once per app session: every map visit
/// reuses the first answer, so the permission prompt is never repeated.
/// Kept in memory only; nothing is stored on the device.
class SessionLocation {
  SessionLocation(this._service);

  final LocationService _service;
  Future<LocationResult>? _result;

  Future<LocationResult> get result => _result ??= _service
      .currentLocation()
      .catchError((Object _) => const LocationResult.unavailable());
}

/// Provides the session's [SessionLocation] and whether map tiles may be
/// downloaded (disabled in widget tests, which have no network).
class MapEnvironment extends InheritedWidget {
  const MapEnvironment({
    super.key,
    required this.location,
    this.networkTiles = true,
    required super.child,
  });

  final SessionLocation location;
  final bool networkTiles;

  static MapEnvironment of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MapEnvironment>()!;

  @override
  bool updateShouldNotify(MapEnvironment oldWidget) =>
      location != oldWidget.location || networkTiles != oldWidget.networkTiles;
}
