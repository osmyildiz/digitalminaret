import 'dart:math' as math;

import 'package:adhan/adhan.dart' as adhan;

import '../../core/enums/calculation_method.dart';
import '../../core/enums/high_latitude_rule.dart';
import '../../core/enums/madhab.dart';
import '../../core/enums/prayer_type.dart';
import '../models/prayer_times_model.dart';

class AdhanService {
  PrayerTimesModel calculatePrayerTimes({
    required double latitude,
    required double longitude,
    required DateTime date,
    required CalculationMethod method,
    required Madhab madhab,
    HighLatitudeRule highLatitudeRule = HighLatitudeRule.auto,
    Map<PrayerType, int> adjustments = const {},
    String adjustmentsKey = '',
    String locationName = '',
  }) {
    final params = _mapMethod(method);
    params.madhab = _mapMadhab(madhab);
    // Umm al-Qura sets Isha as 90 min after Maghrib and leaves ishaAngle
    // null, but adhan computes the twilight-angle night portions for every
    // method and throws on a null angle. With an interval set, the angle is
    // never used for Isha itself, so any value keeps the times unchanged.
    params.ishaAngle ??= 18.0;

    // Resolve "auto" to a concrete rule based on the calculation method:
    // Diyanet publishes the "nearest valid day" freeze for its European
    // calendars; every other authority is closest to the angle-based estimate.
    final resolved = _resolveRule(highLatitudeRule, method);
    final useFreeze = resolved == HighLatitudeRule.nearestDay;
    // Even when freezing, we compute a valid base underneath (angle-based) so
    // the non-frozen prayers and the abnormal-day fallbacks are well-defined.
    params.highLatitudeRule = useFreeze
        ? adhan.HighLatitudeRule.twilight_angle
        : _mapRule(resolved);

    final prayerTimes = adhan.PrayerTimes(
      adhan.Coordinates(latitude, longitude),
      adhan.DateComponents.from(date),
      params,
    );

    var fajr = prayerTimes.fajr;
    var isha = prayerTimes.isha;

    if (useFreeze) {
      final adjusted = _diyanetHighLatitude(
        latitude: latitude,
        date: date,
        fajrAngle: params.fajrAngle,
        ishaAngle: params.ishaAngle ?? 17.0,
        sunrise: prayerTimes.sunrise,
        maghrib: prayerTimes.maghrib,
        baseFajr: fajr,
        baseIsha: isha,
      );
      fajr = adjusted.fajr;
      isha = adjusted.isha;
    }

    // Manual per-prayer fine-tune (minutes), applied last so it shifts the
    // final displayed time regardless of method/madhab/high-latitude rule.
    DateTime tune(DateTime t, PrayerType p) =>
        t.add(Duration(minutes: adjustments[p] ?? 0));

    return PrayerTimesModel(
      fajr: tune(fajr, PrayerType.fajr),
      sunrise: tune(prayerTimes.sunrise, PrayerType.sunrise),
      dhuhr: tune(prayerTimes.dhuhr, PrayerType.dhuhr),
      asr: tune(prayerTimes.asr, PrayerType.asr),
      maghrib: tune(prayerTimes.maghrib, PrayerType.maghrib),
      isha: tune(isha, PrayerType.isha),
      date: DateTime(date.year, date.month, date.day),
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      calculationMethodName: method.name,
      madhabName: madhab.name,
      highLatitudeRuleName: highLatitudeRule.name,
      adjustmentsKey: adjustmentsKey,
    );
  }

  adhan.CalculationParameters _mapMethod(CalculationMethod method) {
    switch (method) {
      case CalculationMethod.isna:
        return adhan.CalculationMethod.north_america.getParameters();
      case CalculationMethod.muslimWorldLeague:
        return adhan.CalculationMethod.muslim_world_league.getParameters();
      case CalculationMethod.turkeyDiyanet:
        return adhan.CalculationMethod.turkey.getParameters();
      case CalculationMethod.egyptian:
        return adhan.CalculationMethod.egyptian.getParameters();
      case CalculationMethod.karachi:
        return adhan.CalculationMethod.karachi.getParameters();
      case CalculationMethod.ummAlQura:
        return adhan.CalculationMethod.umm_al_qura.getParameters();
      case CalculationMethod.dubai:
        return adhan.CalculationMethod.dubai.getParameters();
      case CalculationMethod.singapore:
        return adhan.CalculationMethod.singapore.getParameters();
      case CalculationMethod.tehran:
        return adhan.CalculationMethod.tehran.getParameters();
      case CalculationMethod.franceUoif:
        // Union des Organisations Islamiques de France: 12° / 12°.
        // adhan has no France preset, so we start from `other` and set angles.
        return adhan.CalculationMethod.other.getParameters()
          ..fajrAngle = 12.0
          ..ishaAngle = 12.0;
    }
  }

  adhan.Madhab _mapMadhab(Madhab madhab) {
    switch (madhab) {
      case Madhab.nonHanafi:
        return adhan.Madhab.shafi;
      case Madhab.hanafi:
        return adhan.Madhab.hanafi;
    }
  }

  HighLatitudeRule _resolveRule(HighLatitudeRule rule, CalculationMethod method) {
    if (rule != HighLatitudeRule.auto) {
      return rule;
    }
    return method == CalculationMethod.turkeyDiyanet
        ? HighLatitudeRule.nearestDay
        : HighLatitudeRule.twilightAngle;
  }

  adhan.HighLatitudeRule _mapRule(HighLatitudeRule rule) {
    switch (rule) {
      case HighLatitudeRule.seventhOfNight:
        return adhan.HighLatitudeRule.seventh_of_the_night;
      case HighLatitudeRule.middleOfNight:
        return adhan.HighLatitudeRule.middle_of_the_night;
      case HighLatitudeRule.twilightAngle:
      case HighLatitudeRule.nearestDay:
      case HighLatitudeRule.auto:
        return adhan.HighLatitudeRule.twilight_angle;
    }
  }

  // Diyanet's high-latitude estimate is a fixed *night portion*, reverse-
  // engineered from the official diyanet.gov.tr calendars for Berlin,
  // Copenhagen, Stockholm, Oslo, Helsinki and Amsterdam (28 Jun 2026):
  // İmsak ≈ 0.204·night before sunrise, Yatsı ≈ 0.181·night after sunset.
  // These two constants reproduce all six cities (52–60°N) within ~3 min.
  static const double _diyanetFajrNightFraction = 0.204;
  static const double _diyanetIshaNightFraction = 0.181;

  /// Diyanet's high-latitude Fajr/Isha estimate. When the sun never reaches the
  /// 18°/17° depression (abnormal summer period at high latitude), Diyanet
  /// places İmsak/Yatsı at a fixed fraction of the night rather than by angle.
  /// Sun-relative prayers (sunrise/Dhuhr/Asr/Maghrib) are never abnormal and
  /// stay as computed.
  ({DateTime fajr, DateTime isha}) _diyanetHighLatitude({
    required double latitude,
    required DateTime date,
    required double fajrAngle,
    required double ishaAngle,
    required DateTime sunrise,
    required DateTime maghrib,
    required DateTime baseFajr,
    required DateTime baseIsha,
  }) {
    final decl = _declinationDeg(_dayOfYear(date));
    // Minimum sun depression at solar midnight; below the angle ⇒ abnormal.
    final minDepression = 90.0 - (latitude + decl).abs();

    var fajr = baseFajr;
    var isha = baseIsha;
    final nightMinutes =
        sunrise.add(const Duration(days: 1)).difference(maghrib).inMinutes;

    if (minDepression < fajrAngle) {
      fajr = sunrise.subtract(
        Duration(minutes: (nightMinutes * _diyanetFajrNightFraction).round()),
      );
    }
    if (minDepression < ishaAngle) {
      isha = maghrib.add(
        Duration(minutes: (nightMinutes * _diyanetIshaNightFraction).round()),
      );
    }
    return (fajr: fajr, isha: isha);
  }

  int _dayOfYear(DateTime date) {
    final start = DateTime.utc(date.year, 1, 1);
    return DateTime.utc(date.year, date.month, date.day)
            .difference(start)
            .inDays +
        1;
  }

  /// Rough solar declination (deg); accurate to ~0.3°, ample for deciding
  /// whether an 18° depression is reachable.
  double _declinationDeg(int dayOfYear) {
    return -23.44 * math.cos(2 * math.pi / 365.0 * (dayOfYear + 10));
  }
}
