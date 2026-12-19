import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:upgrader/upgrader.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/locale_defaults.dart';
import '../../core/utils/logger.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/review_service.dart';
import '../../data/models/prayer_times_model.dart';
import '../../data/services/storage_service.dart';
import '../providers/location_provider.dart';
import '../providers/prayer_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/themed_upgrade_alert.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import '../../core/dev/store_shot.dart';
import '../../core/time/date_time_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  // Default true so a mid-bootstrap exception sends the user to onboarding
  // rather than Home with a null location.
  bool _showOnboarding = true;
  // Set when the user already has a saved location but hasn't seen the
  // current "what's new" announcement. Read by HomeScreen on first
  // build to pop the WhatsNew dialog.
  bool _showWhatsNew = false;

  Future<void> _bootstrap() async {
    final storageService = StorageService();
    final settingsProvider = context.read<SettingsProvider>();
    final locationProvider = context.read<LocationProvider>();
    final prayerProvider = context.read<PrayerProvider>();

    try {
      await storageService.incrementAppOpenCount();
      await ReviewService(storageService: storageService).recordAppOpen();

      final isFirstLaunch = !await storageService.hasSettingsBeenSaved();
      final lastSeenOnboarding =
          await storageService.getLastSeenOnboardingVersion();
      await settingsProvider.loadSettings();

      if (isFirstLaunch) {
        final platformLocale = ui.PlatformDispatcher.instance.locale;
        final appLocale = LocaleDefaults.resolveAppLocale(platformLocale);
        final method = LocaleDefaults.resolveCalculationMethod(platformLocale);
        final madhab = LocaleDefaults.resolveMadhab(platformLocale);
        await settingsProvider.saveSettings(
          settingsProvider.settings.copyWith(
            locale: appLocale,
            calculationMethod: method,
            madhab: madhab,
          ),
        );
      }

      await locationProvider.loadLocation();
      if (StoreShot.enabled) {
        await StoreShot.apply(settingsProvider, locationProvider);
      }
      // Fresh installs (no saved location) go through the setup
      // wizard; returning users skip the wizard but, if they haven't
      // seen the current announcement, get a one-time WhatsNew sheet
      // over Home.
      _showOnboarding = locationProvider.location == null;
      _showWhatsNew = !StoreShot.enabled &&
          locationProvider.location != null &&
          lastSeenOnboarding < AppConstants.currentOnboardingVersion;
      if (locationProvider.location != null) {
        prayerProvider.setLocale(settingsProvider.settings.locale);
        prayerProvider.setLiveActivityEnabled(
          settingsProvider.settings.liveActivityEnabled,
        );
        await prayerProvider.loadPrayerTimes();
        prayerProvider.startCountdown();
        final times = prayerProvider.prayerTimes;
        if (times != null) {
          await NotificationService().scheduleAllPrayerNotifications(
            times,
            settingsProvider.settings,
          );
        }
        // Check if user has moved - non-blocking, runs after navigation
        if (!StoreShot.enabled) {
          _refreshLocationInBackground(
            locationProvider,
            prayerProvider,
            settingsProvider,
          );
        }
      }
    } catch (error) {
      AppLogger.debug('Bootstrap error: $error');
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        // Returning users land on Home wrapped in UpgradeAlert — it
        // checks the App Store / Play Store on launch and shows an
        // "update available" dialog when a newer version is published.
        // First-run users (onboarding) already have the latest build.
        builder: (ctx) {
          if (_showOnboarding) {
            return const OnboardingScreen();
          }
          // The in-app "update available" dialog uses the same glassmorphic
          // gold-accent card as the app's other popups (premium
          // promo), tinted for the current day/night prayer phase so
          // it stays legible on both the gold daytime and navy night
          // backgrounds. See ThemedUpgradeAlert for the presentation itself.
          final isDay = _isDaytimeNow(prayerProvider.prayerTimes);
          return ThemedUpgradeAlert(
            isDay: isDay,
            upgrader: Upgrader(
              durationUntilAlertAgain: const Duration(days: 1),
              // Dev-only: --dart-define=FORCE_UPGRADE_ALERT=true forces this
              // dialog to appear regardless of the actual store version, for
              // visually testing ThemedUpgradeAlert on a real device/simulator.
              debugDisplayAlways: const bool.fromEnvironment(
                'FORCE_UPGRADE_ALERT',
              ),
            ),
            showReleaseNotes: false,
            showIgnore: false,
            child: HomeScreen(showWhatsNew: _showWhatsNew),
          );
        },
      ),
    );
  }

  /// Day = between sunrise and sunset, matching the home screen's gold
  /// daytime palette. Used to tint the update dialog so it stays readable.
  bool _isDaytimeNow(PrayerTimesModel? times) {
    if (times == null) return true;
    final now = appNow();
    return now.isAfter(times.sunrise) && now.isBefore(times.maghrib);
  }

  void _refreshLocationInBackground(
    LocationProvider locationProvider,
    PrayerProvider prayerProvider,
    SettingsProvider settingsProvider,
  ) {
    // Fire-and-forget: don't block app startup
    locationProvider.refreshIfMoved().then((moved) async {
      if (!moved || !mounted) return;
      await prayerProvider.recalculateForLocation(locationProvider.location!);
      prayerProvider.startCountdown();
      final times = prayerProvider.prayerTimes;
      if (times != null) {
        await NotificationService().scheduleAllPrayerNotifications(
          times,
          settingsProvider.settings,
        );
      }
    }).catchError((_) {
      // Silently ignore
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFF02030A),
              Color(0xFF071330),
              Color(0xFF02030A),
            ],
            stops: <double>[0.0, 0.55, 1.0],
          ),
        ),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFFFD98F)),
        ),
      ),
    );
  }
}
