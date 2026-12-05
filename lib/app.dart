import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import 'core/enums/prayer_type.dart';
import 'core/time/date_time_provider.dart';
import 'core/utils/adhan_playback_bus.dart';
import 'core/utils/alarm_launch_bus.dart';
import 'features/prayer_alarm/application/alarm_scheduler.dart';
import 'features/prayer_alarm/application/alarm_times_resolver.dart';
import 'features/prayer_alarm/application/snooze_engine.dart';
import 'features/prayer_alarm/data/alarm_kit_service.dart';
import 'features/prayer_alarm/data/alarm_repository.dart';
import 'features/prayer_alarm/data/gravity_deviation_gait_source.dart';
import 'features/prayer_alarm/domain/alarm_config.dart';
import 'features/prayer_alarm/domain/alarm_sounds.dart';
import 'features/prayer_alarm/domain/prayer_time_alarm_config.dart';
import 'features/prayer_alarm/presentation/alarm_ring_screen.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/prayer_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/adhan_service.dart';
import 'data/services/audio_service.dart';
import 'data/services/location_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/storage_service.dart';
import 'presentation/providers/location_provider.dart';
import 'presentation/providers/prayer_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'debug/dhikr_globe_test_page.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/theme/app_theme.dart';

/// Global navigator key so the notification/alarm layer (which lives above
/// the MaterialApp's Navigator) can push the full-screen alarm ring screen.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class DigitalMinaretApp extends StatelessWidget {
  const DigitalMinaretApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService();

    final prayerRepository = PrayerRepository(
      storageService: storageService,
      adhanService: AdhanService(),
    );

    final locationRepository = LocationRepository(
      locationService: LocationService(),
      storageService: storageService,
    );

    final settingsRepository = SettingsRepository(
      storageService: storageService,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) =>
              SettingsProvider(settingsRepository: settingsRepository),
        ),
        ChangeNotifierProvider<LocationProvider>(
          create: (_) =>
              LocationProvider(locationRepository: locationRepository),
        ),
        ChangeNotifierProvider<PrayerProvider>(
          create: (_) => PrayerProvider(prayerRepository: prayerRepository),
        ),
      ],
      child: _NotificationAudioGate(
        child: Consumer<SettingsProvider>(
          builder: (context, settingsProvider, _) {
            return MaterialApp(
              title: 'Digital Minaret',
              navigatorKey: appNavigatorKey,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              locale: Locale(settingsProvider.settings.locale),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const SplashScreen(),
              routes: {
                '/_debug/globe': (_) => const DhikrGlobeTestPage(),
              },
            );
          },
        ),
      ),
    );
  }
}

class _NotificationAudioGate extends StatefulWidget {
  const _NotificationAudioGate({required this.child});

  final Widget child;

  @override
  State<_NotificationAudioGate> createState() => _NotificationAudioGateState();
}

class _NotificationAudioGateState extends State<_NotificationAudioGate>
    with WidgetsBindingObserver {
  final AudioService _audioService = AudioService();
  final NotificationService _notificationService = NotificationService();
  final StorageService _storageService = StorageService();
  final AlarmRepository _alarmRepository = AlarmRepository();
  final AlarmKitService _alarmKit = AlarmKitService();
  late final AlarmScheduler _alarmScheduler = AlarmScheduler(
    plugin: _notificationService.plugin,
    dateTimeProvider: const SystemDateTimeProvider(),
    alarmKit: _alarmKit,
  );
  bool _timezoneRefreshInProgress = false;

  /// A ring screen is up. On iOS one stop tap reaches Dart twice (the live
  /// AlarmKit launch and, on resume, the pending payload the intent also
  /// saved), so later launches are dropped while one is open; otherwise a
  /// second mission screen waits under the first and comes back ringing
  /// after the first is finished.
  bool _ringScreenOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AdhanPlaybackBus.playFullAdhanPrayer.addListener(_playFromNotification);
    AlarmLaunchBus.pending.addListener(_handleAlarmLaunch);
    // iOS 26 AlarmKit: stopping a walk-to-dismiss system alarm opens the app
    // with the ring-screen payload (live while running, else left pending).
    _alarmKit.setLaunchHandler((payload) {
      AlarmLaunchBus.pending.value = payload;
    });
    Future<void>.delayed(const Duration(milliseconds: 500), () async {
      await _refreshOnTimezoneOffsetChange();
      await _checkAndHandleNotificationPayload();
      await _takeAlarmKitLaunch();
      await _rescheduleAlarms();
      await _refreshWidgetAndTimeline();
      _handleAlarmLaunch();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AdhanPlaybackBus.playFullAdhanPrayer.removeListener(_playFromNotification);
    AlarmLaunchBus.pending.removeListener(_handleAlarmLaunch);
    _audioService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Future<void>.delayed(const Duration(milliseconds: 350), () async {
        await _refreshOnTimezoneOffsetChange();
        await _refreshLocationIfMoved();
        await _checkAndHandleNotificationPayload();
        await _takeAlarmKitLaunch();
        await _rescheduleAlarms();
        await _refreshWidgetAndTimeline();
        _handleAlarmLaunch();
      });
    }
  }

  Future<void> _takeAlarmKitLaunch() async {
    final payload = await _alarmKit.takePendingLaunch();
    if (payload != null && payload.isNotEmpty) {
      AlarmLaunchBus.pending.value = payload;
    }
  }

  /// Unconditionally re-push the home widgets + lock-screen timeline on
  /// resume. The TZ/location refreshers above short-circuit in the common
  /// case, so without this the widget/timeline could sit up to 30 min stale
  /// even right after the user used the app.
  Future<void> _refreshWidgetAndTimeline() async {
    if (!mounted) return;
    try {
      await context.read<PrayerProvider>().loadPrayerTimes();
    } catch (error) {
      debugPrint('[Widget] resume refresh skipped: $error');
    }
  }

  /// Re-plan the Tahajjud/Sabah alarms for the upcoming nights from the saved
  /// configs + the current location/method/madhab. No-ops when the user has
  /// never configured an alarm or location isn't ready yet.
  /// Localizations live *below* the MaterialApp, so resolve them through the
  /// navigator's context (this gate sits above MaterialApp's Localizations).
  AppLocalizations? get _alarmL10n {
    final ctx = appNavigatorKey.currentContext;
    return ctx == null ? null : AppLocalizations.of(ctx);
  }

  Future<void> _rescheduleAlarms() async {
    if (!mounted) return;
    try {
      final location = context.read<LocationProvider>().location;
      if (location == null) return;
      final settings = context.read<SettingsProvider>().settings;
      final l10n = _alarmL10n;
      if (l10n == null) return;
      final tahajjud = await _alarmRepository.getTahajjud();
      final sabah = await _alarmRepository.getSabah();
      final prayerTimes = await _alarmRepository.getPrayerTimes();
      if (tahajjud == null && sabah == null && prayerTimes == null) return;
      final sound = await _alarmRepository.getSound();
      final resolver = AlarmTimesResolver(
        adhanService: AdhanService(),
        latitude: location.latitude,
        longitude: location.longitude,
        method: settings.calculationMethod,
        madhab: settings.madhab,
        highLatitudeRule: settings.highLatitudeRule,
        adjustments: settings.prayerAdjustments,
      );
      await _alarmScheduler.reschedule(
        tahajjud: tahajjud ??
            const AlarmConfig(kind: AlarmKind.tahajjud, enabled: false),
        sabah:
            sabah ?? const AlarmConfig(kind: AlarmKind.sabah, enabled: false),
        timesFor: resolver.timesFor,
        sound: sound,
        l10n: l10n,
        prayerTimes: prayerTimes ?? const PrayerTimeAlarmConfig(),
        allTimesFor: resolver.allTimesFor,
      );
      debugPrint('[Alarm] alarms rescheduled');
    } catch (error) {
      debugPrint('[Alarm] reschedule skipped: $error');
    }
  }

  /// When an alarm fired (via full-screen intent / tap), open the ring screen.
  Future<void> _handleAlarmLaunch() async {
    final payload = AlarmLaunchBus.pending.value;
    if (payload == null) return;
    final launch = AlarmLaunch.tryParse(payload);
    AlarmLaunchBus.pending.value = null;
    if (launch == null) return;

    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return;
    if (_ringScreenOpen) {
      debugPrint('[Alarm] ring screen already open; launch ignored');
      return;
    }
    _ringScreenOpen = true;

    final AlarmSound sound;
    try {
      sound = await _alarmRepository.getSound();
    } catch (_) {
      _ringScreenOpen = false;
      rethrow;
    }

    navigator
        .push(
      MaterialPageRoute<void>(
        builder: (_) => AlarmRingScreen(
          kind: launch.kind,
          deadline: launch.deadline,
          requiredSteps: launch.requiredSteps,
          mission: launch.mission,
          soundAsset: sound.assetPath,
          gaitSource: GravityDeviationGaitSource(),
          snoozeEngine:
              SnoozeEngine(dateTimeProvider: const SystemDateTimeProvider()),
          onDismissed: (_) async {
            await _alarmScheduler.cancelRinging(launch.id);
            navigator.maybePop();
          },
          // Dhikr finished: silence the system alarm but keep the screen up
          // for the completion card.
          onSilenced: () => _alarmScheduler.cancelRinging(launch.id),
          onSnoozed: (next) async {
            final l10n = _alarmL10n;
            await _alarmScheduler.cancelRinging(launch.id);
            if (l10n != null) {
              await _alarmScheduler.scheduleSnooze(
                kind: launch.kind,
                fireTime: next,
                deadline: launch.deadline,
                requiredSteps: launch.requiredSteps,
                mission: launch.mission,
                sound: sound,
                l10n: l10n,
              );
            }
            navigator.maybePop();
          },
          onHandoff: () async {
            // Capture messenger + message before the await (Tahajjud ended at
            // Fajr without completion — tell the user).
            final ctx = appNavigatorKey.currentContext;
            final messenger = ctx == null ? null : ScaffoldMessenger.of(ctx);
            final missedMsg =
                (ctx != null && launch.kind == AlarmKind.tahajjud)
                    ? AppLocalizations.of(ctx)?.paMissedTahajjud
                    : null;
            await _alarmScheduler.cancelRinging(launch.id);
            navigator.maybePop();
            if (messenger != null && missedMsg != null) {
              messenger.showSnackBar(SnackBar(content: Text(missedMsg)));
            }
          },
        ),
      ),
    )
        .whenComplete(() => _ringScreenOpen = false);
  }

  Future<void> _refreshOnTimezoneOffsetChange() async {
    if (_timezoneRefreshInProgress) {
      return;
    }
    _timezoneRefreshInProgress = true;

    try {
      final prayerProvider = context.read<PrayerProvider>();
      final settingsProvider = context.read<SettingsProvider>();
      final currentOffsetMinutes = DateTime.now().timeZoneOffset.inMinutes;
      final lastOffsetMinutes = await _storageService
          .getLastTimezoneOffsetMinutes();

      if (lastOffsetMinutes == null) {
        await _storageService.setLastTimezoneOffsetMinutes(
          currentOffsetMinutes,
        );
        return;
      }

      if (lastOffsetMinutes == currentOffsetMinutes) {
        return;
      }

      await _storageService.setLastTimezoneOffsetMinutes(currentOffsetMinutes);

      final location = await _storageService.getLocation();
      if (location == null) {
        return;
      }

      await prayerProvider.recalculateForLocation(location);
      prayerProvider.startCountdown();

      final times = prayerProvider.prayerTimes;
      if (times != null) {
        // Timezone shift (e.g. DST) → previously-written schedule is
        // now wrong by the offset delta. Force a full rewrite even
        // if we already wrote earlier today.
        await _notificationService.scheduleAllPrayerNotifications(
          times,
          settingsProvider.settings,
          forceRefresh: true,
        );
      }
      debugPrint(
        '[Timezone] offset changed ($lastOffsetMinutes -> '
        '$currentOffsetMinutes). Prayer times and notifications refreshed.',
      );
    } catch (error) {
      debugPrint('[Timezone] refresh skipped due to error: $error');
    } finally {
      _timezoneRefreshInProgress = false;
    }
  }

  Future<void> _refreshLocationIfMoved() async {
    try {
      final locationProvider = context.read<LocationProvider>();
      if (locationProvider.location == null) {
        return;
      }
      final moved = await locationProvider.refreshIfMoved();
      if (!moved || !mounted) {
        return;
      }
      final prayerProvider = context.read<PrayerProvider>();
      final settingsProvider = context.read<SettingsProvider>();
      await prayerProvider.recalculateForLocation(locationProvider.location!);
      prayerProvider.startCountdown();
      final times = prayerProvider.prayerTimes;
      if (times != null) {
        // City change → lat/lon shift large enough that today's prayer
        // times are different. Force the multi-day rewrite; the
        // idempotency key includes lat/lon but a city move can also
        // happen mid-day so we don't rely on that alone.
        await _notificationService.scheduleAllPrayerNotifications(
          times,
          settingsProvider.settings,
          forceRefresh: true,
        );
      }
      debugPrint(
        '[Location] moved to ${locationProvider.location!.cityName}. '
        'Prayer times and notifications refreshed.',
      );
    } catch (error) {
      debugPrint('[Location] auto-refresh skipped: $error');
    }
  }

  Future<void> _checkAndHandleNotificationPayload() async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final pending = NotificationService.takePendingPrayerFromLaunch();
      final launchPrayer = await _notificationService
          .consumeLaunchPrayerIfAny();
      final prayer = launchPrayer ?? pending;
      if (prayer != null && prayer.isNotEmpty) {
        AdhanPlaybackBus.playFullAdhanPrayer.value = prayer;
        await _playFromNotification();
        return;
      }
      if (attempt < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
  }

  Future<void> _playFromNotification() async {
    final prayerName = AdhanPlaybackBus.playFullAdhanPrayer.value;
    if (prayerName == null || prayerName.isEmpty) {
      return;
    }
    AdhanPlaybackBus.playFullAdhanPrayer.value = null;

    final settings = context.read<SettingsProvider>().settings;
    final prayerType = PrayerType.values.firstWhere(
      (p) => p.name == prayerName,
      orElse: () => PrayerType.isha,
    );
    await _audioService.playFullAdhanForPrayer(
      prayerType: prayerType,
      selectedPackId: settings.selectedAdhanPackId,
      playPostAdhanDua: settings.postAdhanDuaEnabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
