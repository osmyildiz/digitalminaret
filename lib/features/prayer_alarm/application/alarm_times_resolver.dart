import '../../../core/enums/calculation_method.dart';
import '../../../core/enums/high_latitude_rule.dart';
import '../../../core/enums/madhab.dart';
import '../../../core/enums/prayer_type.dart';
import '../../../data/services/adhan_service.dart';
import '../domain/night_window.dart';
import 'alarm_scheduler.dart';

/// Binds the existing [AdhanService] + the user's location/method/madhab into
/// the [PrayerTimesForDate] closure the alarm module needs, and builds the
/// upcoming [NightWindow]. The module never recomputes prayer times itself
/// (SPEC §0) — it goes through this single adapter.
class AlarmTimesResolver {
  AlarmTimesResolver({
    required AdhanService adhanService,
    required double latitude,
    required double longitude,
    required CalculationMethod method,
    required Madhab madhab,
    HighLatitudeRule highLatitudeRule = HighLatitudeRule.auto,
    Map<PrayerType, int> adjustments = const {},
  })  : _adhan = adhanService,
        _adjustments = adjustments,
        _lat = latitude,
        _lon = longitude,
        _method = method,
        _madhab = madhab,
        _highLatitudeRule = highLatitudeRule;

  final AdhanService _adhan;
  final double _lat;
  final double _lon;
  final CalculationMethod _method;
  final Madhab _madhab;
  final HighLatitudeRule _highLatitudeRule;

  /// The user's per-prayer minute fine-tune. Applied only to [allTimesFor]
  /// (the prayer-time alarms must match the times the app displays); the
  /// Tahajjud/Sabah night math keeps using the astronomical times.
  final Map<PrayerType, int> _adjustments;

  PrayerDayTimes timesFor(DateTime date) {
    final t = _adhan.calculatePrayerTimes(
      latitude: _lat,
      longitude: _lon,
      date: date,
      method: _method,
      madhab: _madhab,
      highLatitudeRule: _highLatitudeRule,
    );
    return PrayerDayTimes(
      fajr: t.fajr,
      sunrise: t.sunrise,
      maghrib: t.maghrib,
    );
  }

  /// The five prayer times of [date] as displayed in the app (adjustments
  /// applied), for the optional prayer-time alarms.
  Map<PrayerType, DateTime> allTimesFor(DateTime date) {
    final t = _adhan.calculatePrayerTimes(
      latitude: _lat,
      longitude: _lon,
      date: date,
      method: _method,
      madhab: _madhab,
      highLatitudeRule: _highLatitudeRule,
      adjustments: _adjustments,
    );
    return {
      PrayerType.fajr: t.fajr,
      PrayerType.dhuhr: t.dhuhr,
      PrayerType.asr: t.asr,
      PrayerType.maghrib: t.maghrib,
      PrayerType.isha: t.isha,
    };
  }

  /// The Shariah night that starts on the evening of [now]'s calendar date.
  NightWindow upcomingNight(DateTime now) => AlarmScheduler.buildNight(
        DateTime(now.year, now.month, now.day),
        timesFor,
      );
}
