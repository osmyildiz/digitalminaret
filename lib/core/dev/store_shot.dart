import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../data/models/location_model.dart';
import '../utils/alarm_launch_bus.dart';
import '../../features/prayer_alarm/application/alarm_scheduler.dart';
import '../../features/prayer_alarm/application/gait_verifier.dart';
import '../../features/prayer_alarm/data/alarm_repository.dart';
import '../../features/prayer_alarm/domain/alarm_config.dart';
import '../../features/prayer_alarm/domain/sahur_alarm_config.dart';
import '../../presentation/providers/location_provider.dart';
import '../../presentation/providers/settings_provider.dart';
import '../time/date_time_provider.dart';
import '../enums/time_format.dart';
import '../utils/locale_defaults.dart';

/// Dev-only setup for App Store screenshots, read from the launch
/// environment (`SIMCTL_CHILD_SHOT_LOCALE=tr xcrun simctl launch …`) and
/// ignored in release builds:
///
///   SHOT_LOCALE=tr  SHOT_CITY="41.0082,28.9784,İstanbul,TR"
///   SHOT_NOW=2027-02-17T16:20  (see appNow)  SHOT_SCREEN=imsakiye
///
/// With SHOT_LOCALE set the launch applies the language, the city and that
/// country's calculation method, and shows no prompts.
class StoreShot {
  StoreShot._();

  // iOS does not hand SIMCTL_CHILD_* variables to Dart, so capture.sh also
  // writes them to <app container>/tmp/store_shot.env (KEY=VALUE lines).
  static final Map<String, String> _vars = _load();

  static Map<String, String> _load() {
    if (kReleaseMode) return const {};
    final vars = <String, String>{};
    try {
      final file = File('${Directory.systemTemp.path}/store_shot.env');
      if (file.existsSync()) {
        for (final line in file.readAsLinesSync()) {
          final i = line.indexOf('=');
          if (i > 0) vars[line.substring(0, i)] = line.substring(i + 1);
        }
      }
    } catch (_) {}
    try {
      for (final e in Platform.environment.entries) {
        if (e.key.startsWith('SHOT_')) vars[e.key] = e.value;
      }
    } catch (_) {}
    return vars;
  }

  static String _env(String key) => _vars[key] ?? '';

  static final String locale = _env('SHOT_LOCALE');
  static final String city = _env('SHOT_CITY');
  static final String screen = _env('SHOT_SCREEN');

  /// SHOT_HOLY=2027-03-05 shows that day's full-screen greeting.
  static final String holyDay = _env('SHOT_HOLY');

  /// SHOT_NOW=2027-02-17T16:20, see [appNow].
  static final String now = _env('SHOT_NOW');

  static bool get enabled => locale.isNotEmpty;

  static Future<void> apply(
    SettingsProvider settings,
    LocationProvider location,
  ) async {
    final parts = city.split(',');
    final country = parts.length == 4 ? parts[3] : '';
    await settings.saveSettings(
      settings.settings.copyWith(
        locale: locale,
        calculationMethod: LocaleDefaults.resolveCalculationMethod(
          Locale(locale, country),
        ),
        madhab: LocaleDefaults.resolveMadhab(Locale(locale, country)),
        timeFormat: locale == 'en' ? TimeFormat.h12 : TimeFormat.h24,
      ),
    );
    // The imsakiye shot shows the sahur alarm switched on (stored only;
    // nothing is scheduled).
    await AlarmRepository().saveSahur(
      const SahurAlarmConfig(enabled: true, mission: DismissMission.walk),
    );
    if (parts.length == 4) {
      await location.setManualLocation(
        LocationModel(
          latitude: double.parse(parts[0]),
          longitude: double.parse(parts[1]),
          cityName: parts[2],
          countryCode: country,
        ),
      );
    }
  }

  /// SHOT_SCREEN=`ring:KIND:MISSION`, e.g. ring:tahajjud:walk, opens the
  /// alarm ring screen (silent) as if that alarm had fired.
  static void openRing() {
    final p = screen.split(':');
    if (p.length != 3 || p[0] != 'ring') return;
    final mission = DismissMission.values.byName(p[2]);
    final deadline = appNow().add(const Duration(hours: 1, minutes: 12));
    AlarmLaunchBus.pending.value = [
      PlannedAlarm.payloadPrefix,
      p[1],
      deadline.millisecondsSinceEpoch,
      30,
      999,
      mission.index,
    ].join(':');
  }

  /// A step source that reports a few steps, so the walk mission shows
  /// progress.
  static GaitSource gaitSource() => _ShotGait();
}

class _ShotGait implements GaitSource {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Stream<void> steps() => Stream<void>.periodic(
        const Duration(milliseconds: 380),
      ).take(19);
}
