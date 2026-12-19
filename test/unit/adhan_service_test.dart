import 'package:digitalminaret/core/enums/calculation_method.dart';
import 'package:digitalminaret/core/enums/high_latitude_rule.dart';
import 'package:digitalminaret/core/enums/madhab.dart';
import 'package:digitalminaret/core/enums/prayer_type.dart';
import 'package:digitalminaret/data/services/adhan_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// adhan returns UTC instants; convert to local clock minutes-of-day.
int _localMinutes(DateTime utc, int offsetHours) {
  final t = utc.toUtc().add(Duration(hours: offsetHours));
  return t.hour * 60 + t.minute;
}

int _hm(int h, int m) => h * 60 + m;

void main() {
  final service = AdhanService();
  // Representative cities. Offsets are the summer (DST) / winter values.
  const istanbul = (lat: 41.0082, lng: 28.9784);
  const berlin = (lat: 52.5200, lng: 13.4050);
  const paris = (lat: 48.8566, lng: 2.3522);
  final summer = DateTime(2026, 6, 28);
  final winter = DateTime(2026, 12, 21);

  void expectClose(int actual, int expected, {int tol = 3, String? reason}) {
    expect((actual - expected).abs() <= tol, isTrue,
        reason: '${reason ?? ''} got ${actual ~/ 60}:${actual % 60}, '
            'expected ~${expected ~/ 60}:${expected % 60}');
  }

  group('Turkey/Diyanet inside Turkey is unchanged (exact)', () {
    test('Istanbul summer matches official Diyanet 03:27 / 22:38', () {
      final t = service.calculatePrayerTimes(
        latitude: istanbul.lat,
        longitude: istanbul.lng,
        date: summer,
        method: CalculationMethod.turkeyDiyanet,
        madhab: Madhab.nonHanafi,
      );
      expectClose(_localMinutes(t.fajr, 3), _hm(3, 27), reason: 'Istanbul Fajr');
      expectClose(_localMinutes(t.isha, 3), _hm(22, 38), reason: 'Istanbul Isha');
    });

    test('Istanbul winter unaffected by high-lat logic', () {
      final t = service.calculatePrayerTimes(
        latitude: istanbul.lat,
        longitude: istanbul.lng,
        date: winter,
        method: CalculationMethod.turkeyDiyanet,
        madhab: Madhab.nonHanafi,
      );
      expectClose(_localMinutes(t.fajr, 3), _hm(6, 46), reason: 'Istanbul winter Fajr');
    });
  });

  group('Diyanet night-portion high latitude (official diyanet.gov.tr)', () {
    test('Berlin summer auto ≈ official 03:12 / 22:57', () {
      final t = service.calculatePrayerTimes(
        latitude: berlin.lat,
        longitude: berlin.lng,
        date: summer,
        method: CalculationMethod.turkeyDiyanet,
        madhab: Madhab.nonHanafi,
        // auto → Diyanet night-portion high-latitude rule
      );
      // Night-portion estimate vs official diyanet.gov.tr Berlin 03:12 / 22:57.
      expectClose(_localMinutes(t.fajr, 2), _hm(3, 12), tol: 5, reason: 'Berlin Fajr');
      expectClose(_localMinutes(t.isha, 2), _hm(22, 57), tol: 5, reason: 'Berlin Isha');
    });

    test('Berlin winter (real twilight exists) is NOT frozen', () {
      final t = service.calculatePrayerTimes(
        latitude: berlin.lat,
        longitude: berlin.lng,
        date: winter,
        method: CalculationMethod.turkeyDiyanet,
        madhab: Madhab.nonHanafi,
      );
      // Real 18° angle ~06:07, far from any freeze value.
      expectClose(_localMinutes(t.fajr, 1), _hm(6, 7), reason: 'Berlin winter Fajr');
    });
  });

  group('France UOIF (12°) reproduces the official French standard', () {
    test('Paris summer ≈ UOIF 04:15 / 23:32', () {
      final t = service.calculatePrayerTimes(
        latitude: paris.lat,
        longitude: paris.lng,
        date: summer,
        method: CalculationMethod.franceUoif,
        madhab: Madhab.nonHanafi,
      );
      expectClose(_localMinutes(t.fajr, 2), _hm(4, 11), tol: 10, reason: 'Paris UOIF Fajr');
      expectClose(_localMinutes(t.isha, 2), _hm(23, 37), tol: 10, reason: 'Paris UOIF Isha');
    });
  });

  group('Non-Diyanet methods use angle-based, not the broken midnight rule', () {
    test('Berlin summer MWL auto → angle-based ≈ 02:36 / 23:36 (not 01:xx)', () {
      final t = service.calculatePrayerTimes(
        latitude: berlin.lat,
        longitude: berlin.lng,
        date: summer,
        method: CalculationMethod.muslimWorldLeague,
        madhab: Madhab.nonHanafi,
      );
      final fajr = _localMinutes(t.fajr, 2);
      expectClose(fajr, _hm(2, 36), tol: 6, reason: 'Berlin MWL Fajr');
      // The old middle_of_night bug produced ~01:09; ensure we're well clear.
      expect(fajr > _hm(2, 0), isTrue, reason: 'Fajr must not be in the 01:xx hour');
    });

    test('Explicit middleOfNight override still available (reproduces old value)', () {
      final t = service.calculatePrayerTimes(
        latitude: berlin.lat,
        longitude: berlin.lng,
        date: summer,
        method: CalculationMethod.muslimWorldLeague,
        madhab: Madhab.nonHanafi,
        highLatitudeRule: HighLatitudeRule.middleOfNight,
      );
      expectClose(_localMinutes(t.fajr, 2), _hm(1, 9), tol: 6, reason: 'Berlin middleOfNight Fajr');
    });
  });

  test('highLatitudeRuleName is persisted on the model', () {
    final t = service.calculatePrayerTimes(
      latitude: paris.lat,
      longitude: paris.lng,
      date: summer,
      method: CalculationMethod.franceUoif,
      madhab: Madhab.nonHanafi,
      highLatitudeRule: HighLatitudeRule.twilightAngle,
    );
    expect(t.highLatitudeRuleName, HighLatitudeRule.twilightAngle.name);
  });

  group('Manual per-prayer fine-tune (minutes)', () {
    test('shifts each prayer by its offset, others unchanged', () {
      final base = service.calculatePrayerTimes(
        latitude: istanbul.lat,
        longitude: istanbul.lng,
        date: summer,
        method: CalculationMethod.turkeyDiyanet,
        madhab: Madhab.nonHanafi,
      );
      final tuned = service.calculatePrayerTimes(
        latitude: istanbul.lat,
        longitude: istanbul.lng,
        date: summer,
        method: CalculationMethod.turkeyDiyanet,
        madhab: Madhab.nonHanafi,
        adjustments: const {PrayerType.fajr: -5, PrayerType.isha: 10},
      );
      expect(tuned.fajr.difference(base.fajr).inMinutes, -5);
      expect(tuned.isha.difference(base.isha).inMinutes, 10);
      // Untouched prayers stay identical.
      expect(tuned.dhuhr, base.dhuhr);
      expect(tuned.maghrib, base.maghrib);
    });
  });

  group('Umm al-Qura (Isha by interval, no Isha angle)', () {
    // Regression: the auto high-latitude rule is twilight_angle, and adhan
    // threw "ishaAngle's value isn't defined" for Umm al-Qura, so Makkah
    // users got no prayer times at all (1.2.6 to 1.2.8 builds 39-40).
    test('Makkah computes, Isha is 90 min after Maghrib', () {
      final t = service.calculatePrayerTimes(
        latitude: 21.4225,
        longitude: 39.8262,
        date: DateTime(2027, 2, 17),
        method: CalculationMethod.ummAlQura,
        madhab: Madhab.nonHanafi,
      );
      expect(t.isha.difference(t.maghrib), const Duration(minutes: 90));
    });

    test('every method and rule computes for Makkah and Berlin', () {
      for (final m in CalculationMethod.values) {
        for (final r in HighLatitudeRule.values) {
          for (final c in [(21.4225, 39.8262), (52.52, 13.405)]) {
            service.calculatePrayerTimes(
              latitude: c.$1,
              longitude: c.$2,
              date: summer,
              method: m,
              madhab: Madhab.nonHanafi,
              highLatitudeRule: r,
            );
          }
        }
      }
    });
  });
}
