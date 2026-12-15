import '../../../core/rules/season_rules_service.dart';
import '../../../data/models/location_model.dart';
import '../../../data/models/settings_model.dart';
import '../../../data/services/adhan_service.dart';
import '../../../l10n/app_localizations.dart';
import '../data/alarm_repository.dart';
import '../domain/alarm_config.dart';
import '../domain/prayer_time_alarm_config.dart';
import '../domain/sahur_alarm_config.dart';
import 'alarm_scheduler.dart';
import 'alarm_times_resolver.dart';

/// Re-plans every alarm of this module from the saved configs. Returns false
/// when nothing was ever configured (nothing to do).
Future<bool> rescheduleSavedAlarms({
  required AlarmScheduler scheduler,
  required AlarmRepository repository,
  required LocationModel location,
  required SettingsModel settings,
  required AppLocalizations l10n,
}) async {
  final tahajjud = await repository.getTahajjud();
  final sabah = await repository.getSabah();
  final prayerTimes = await repository.getPrayerTimes();
  final sahur = await repository.getSahur();
  if (tahajjud == null &&
      sabah == null &&
      prayerTimes == null &&
      sahur == null) {
    return false;
  }
  final resolver = AlarmTimesResolver(
    adhanService: AdhanService(),
    latitude: location.latitude,
    longitude: location.longitude,
    method: settings.calculationMethod,
    madhab: settings.madhab,
    highLatitudeRule: settings.highLatitudeRule,
    adjustments: settings.prayerAdjustments,
  );
  await scheduler.reschedule(
    tahajjud:
        tahajjud ?? const AlarmConfig(kind: AlarmKind.tahajjud, enabled: false),
    sabah: sabah ?? const AlarmConfig(kind: AlarmKind.sabah, enabled: false),
    timesFor: resolver.timesFor,
    sound: await repository.getSound(),
    l10n: l10n,
    prayerTimes: prayerTimes ?? const PrayerTimeAlarmConfig(),
    allTimesFor: resolver.allTimesFor,
    sahur: sahur ?? const SahurAlarmConfig(),
    isRamadan: const DefaultSeasonRulesService().isRamadan,
  );
  return true;
}
