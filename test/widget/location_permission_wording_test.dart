// App Store guideline 5.1.1(iv): a button that opens the system location
// prompt must use neutral wording, not "Use Current Location".
import 'package:digitalminaret/data/repositories/location_repository.dart';
import 'package:digitalminaret/data/repositories/settings_repository.dart';
import 'package:digitalminaret/data/services/location_service.dart';
import 'package:digitalminaret/data/services/storage_service.dart';
import 'package:digitalminaret/l10n/app_localizations.dart';
import 'package:digitalminaret/presentation/providers/location_provider.dart';
import 'package:digitalminaret/presentation/providers/prayer_provider.dart';
import 'package:digitalminaret/presentation/providers/settings_provider.dart';
import 'package:digitalminaret/presentation/screens/onboarding_screen.dart';
import 'package:digitalminaret/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_support/fakes/fake_geolocator_gateway.dart';
import '../test_support/mocks/mocks.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required LocationPermission permission,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = StorageService();
    final settings = SettingsProvider(
      settingsRepository: SettingsRepository(storageService: storage),
    );
    await settings.loadSettings();
    final location = LocationProvider(
      locationRepository: LocationRepository(
        locationService: LocationService(
          geolocatorGateway: FakeGeolocatorGateway(
            permission: permission,
            position: fakePosition(latitude: 40.7128, longitude: -74.0060),
          ),
        ),
        storageService: storage,
      ),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
          ChangeNotifierProvider<LocationProvider>.value(value: location),
          ChangeNotifierProvider<PrayerProvider>.value(
            value: PrayerProvider(prayerRepository: MockPrayerRepository()),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('onboarding ($locale) asks for location neutrally', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const OnboardingScreen(),
        permission: LocationPermission.denied,
        locale: locale,
      );
      final l10n = lookupAppLocalizations(locale);
      expect(find.text(l10n.useCurrentLocation), findsNothing);
      expect(find.text(l10n.continueButton), findsOneWidget);
      expect(find.text(l10n.locationPurpose), findsOneWidget);
      expect(find.text(l10n.getStarted), findsOneWidget);
    });
  }

  const settingsScreen = SettingsScreen(
    runBootTasks: false,
    section: SettingsSection.location,
  );

  testWidgets('settings is neutral while the prompt can still appear', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      settingsScreen,
      permission: LocationPermission.denied,
    );
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Use Current Location'), findsNothing);
  });

  for (final permission in [
    LocationPermission.whileInUse,
    LocationPermission.deniedForever,
  ]) {
    testWidgets('settings keeps its label when $permission', (tester) async {
      await pumpScreen(tester, settingsScreen, permission: permission);
      expect(find.text('Use Current Location'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);
    });
  }
}
