// A resume-triggered location refresh must stay silent and must not
// re-enter. On Android a re-entering refresh re-opened the Google
// Location Accuracy dialog on every resume (dismissing the dialog is
// itself a resume), locking the user out of the app.
import 'dart:async';

import 'package:digitalminaret/data/models/location_model.dart';
import 'package:digitalminaret/data/repositories/location_repository.dart';
import 'package:digitalminaret/data/services/location_service.dart';
import 'package:digitalminaret/data/services/storage_service.dart';
import 'package:digitalminaret/presentation/providers/location_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test_support/fakes/fake_geolocator_gateway.dart';

class _CityGeocoder implements GeocodingGateway {
  @override
  Future<List<Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async => [const Placemark(locality: 'New York')];

  @override
  Future<List<Location>> locationFromAddress(String address) async =>
      const <Location>[];
}

const _albany = LocationModel(
  latitude: 42.6526,
  longitude: -73.7562,
  cityName: 'Albany',
  countryCode: 'US',
);

void main() {
  late FakeGeolocatorGateway gateway;
  late DateTime clock;

  Future<LocationProvider> buildProvider({
    LocationPermission permission = LocationPermission.whileInUse,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = StorageService();
    await storage.saveLocation(_albany);
    gateway = FakeGeolocatorGateway(
      permission: permission,
      // New York City, ~210 km from Albany.
      position: fakePosition(latitude: 40.7128, longitude: -74.0060),
    );
    final provider = LocationProvider(
      locationRepository: LocationRepository(
        locationService: LocationService(
          geolocatorGateway: gateway,
          geocodingGateway: _CityGeocoder(),
        ),
        storageService: storage,
      ),
      now: () => clock,
    );
    await provider.loadLocation();
    return provider;
  }

  setUp(() {
    clock = DateTime(2026, 11, 9, 17);
  });

  test('a second refresh while one is in flight does not re-enter', () async {
    final provider = await buildProvider();
    gateway.silentGate = Completer<void>();

    final first = provider.refreshIfMoved();
    await pumpEventQueue();
    expect(gateway.silentPositionCalls, 1);

    // Resume fires again (e.g. a system dialog was dismissed).
    expect(await provider.refreshIfMoved(), isFalse);
    expect(await provider.refreshIfMoved(), isFalse);
    expect(gateway.silentPositionCalls, 1);

    gateway.silentGate!.complete();
    expect(await first, isTrue);
    expect(provider.location!.cityName, 'New York');
    expect(gateway.silentPositionCalls, 1);
  });

  test('never prompts: no permission request, no foreground fix', () async {
    final provider = await buildProvider();

    await provider.refreshIfMoved();

    expect(gateway.requestPermissionCalls, 0);
    expect(gateway.currentPositionCalls, 0);
  });

  test('denied permission is not requested on a silent refresh', () async {
    final provider = await buildProvider(
      permission: LocationPermission.denied,
    );

    expect(await provider.refreshIfMoved(), isFalse);
    expect(gateway.requestPermissionCalls, 0);
    expect(gateway.silentPositionCalls, 0);
    expect(provider.location!.cityName, 'Albany');
  });

  test('resumes inside the cooldown do not touch the location stack',
      () async {
    final provider = await buildProvider();
    expect(await provider.refreshIfMoved(), isTrue);
    expect(gateway.silentPositionCalls, 1);

    clock = clock.add(const Duration(minutes: 1));
    expect(await provider.refreshIfMoved(), isFalse);
    expect(gateway.silentPositionCalls, 1);

    clock = clock.add(LocationProvider.silentRefreshCooldown);
    await provider.refreshIfMoved();
    expect(gateway.silentPositionCalls, 2);
  });
}
