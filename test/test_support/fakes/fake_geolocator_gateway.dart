import 'dart:async';

import 'package:digitalminaret/data/services/location_service.dart';
import 'package:geolocator/geolocator.dart';

Position fakePosition({required double latitude, required double longitude}) {
  return Position(
    longitude: longitude,
    latitude: latitude,
    timestamp: DateTime.now(),
    accuracy: 1,
    altitude: 0,
    altitudeAccuracy: 1,
    heading: 0,
    headingAccuracy: 1,
    speed: 0,
    speedAccuracy: 1,
  );
}

class FakeGeolocatorGateway implements GeolocatorGateway {
  FakeGeolocatorGateway({
    required this.permission,
    required this.position,
    this.enabled = true,
  });

  final LocationPermission permission;
  final Position position;
  final bool enabled;

  /// When set, [getPositionSilently] waits on it, so a test can hold a
  /// background refresh in flight.
  Completer<void>? silentGate;

  int requestPermissionCalls = 0;
  int currentPositionCalls = 0;
  int silentPositionCalls = 0;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<Position> getCurrentPosition() async {
    currentPositionCalls++;
    return position;
  }

  @override
  Future<Position?> getPositionSilently() async {
    silentPositionCalls++;
    final gate = silentGate;
    if (gate != null) {
      await gate.future;
    }
    return position;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;

  @override
  Future<LocationPermission> requestPermission() async {
    requestPermissionCalls++;
    return permission;
  }
}
