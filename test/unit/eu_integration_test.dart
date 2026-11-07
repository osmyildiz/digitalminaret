// ignore_for_file: avoid_print
import 'dart:ui';

import 'package:digitalminaret/core/enums/calculation_method.dart';
import 'package:digitalminaret/core/enums/madhab.dart';
import 'package:digitalminaret/core/utils/locale_defaults.dart';
import 'package:digitalminaret/data/services/adhan_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// End-to-end: a user in country X with device locale L gets
/// resolveCalculationMethod(L) + resolveMadhab(L), fed into AdhanService with
/// the default `auto` high-latitude rule. This is exactly the shipped path.
void main() {
  final adhan = AdhanService();
  final summer = DateTime(2026, 6, 28);
  final winter = DateTime(2026, 12, 21);

  int mins(DateTime utc, int off) {
    final t = utc.toUtc().add(Duration(hours: off));
    return t.hour * 60 + t.minute;
  }

  String fmt(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  ({int fajr, int sunrise, int dhuhr, int asr, int maghrib, int isha,
      CalculationMethod method, Madhab madhab}) compute(
    Locale locale,
    double lat,
    double lng,
    DateTime date,
    int off,
  ) {
    final method = LocaleDefaults.resolveCalculationMethod(locale);
    final madhab = LocaleDefaults.resolveMadhab(locale);
    final t = adhan.calculatePrayerTimes(
      latitude: lat,
      longitude: lng,
      date: date,
      method: method,
      madhab: madhab,
    );
    return (
      fajr: mins(t.fajr, off),
      sunrise: mins(t.sunrise, off),
      dhuhr: mins(t.dhuhr, off),
      asr: mins(t.asr, off),
      maghrib: mins(t.maghrib, off),
      isha: mins(t.isha, off),
      method: method,
      madhab: madhab,
    );
  }

  void close(int a, int b, int tol, String why) {
    expect((a - b).abs() <= tol, isTrue,
        reason: '$why: got ${fmt(a)}, expected ~${fmt(b)} (±$tol)');
  }

  int hm(int h, int m) => h * 60 + m;

  // ---- FRANCE ----
  group('France → UOIF 12°', () {
    test('Paris summer ≈ official UOIF 04:15 / 23:32', () {
      final r = compute(const Locale('fr', 'FR'), 48.8566, 2.3522, summer, 2);
      print('Paris  method=${r.method.name} madhab=${r.madhab.name}  '
          'Fajr ${fmt(r.fajr)} Sun ${fmt(r.sunrise)} Dhuhr ${fmt(r.dhuhr)} '
          'Asr ${fmt(r.asr)} Maghrib ${fmt(r.maghrib)} Isha ${fmt(r.isha)}');
      expect(r.method, CalculationMethod.franceUoif);
      expect(r.madhab, Madhab.nonHanafi);
      close(r.fajr, hm(4, 15), 12, 'Paris Fajr');
      close(r.isha, hm(23, 32), 12, 'Paris Isha');
    });
    test('Marseille summer ≈ UOIF 04:39 / 22:45', () {
      final r = compute(const Locale('fr', 'FR'), 43.2965, 5.3698, summer, 2);
      print('Marseille  Fajr ${fmt(r.fajr)} Isha ${fmt(r.isha)}');
      close(r.fajr, hm(4, 39), 8, 'Marseille Fajr');
      close(r.isha, hm(22, 45), 8, 'Marseille Isha');
    });
  });

  // ---- DIYANET night-portion high latitude, vs OFFICIAL diyanet.gov.tr ----
  // 28 Jun 2026 values pulled from namazvakitleri.diyanet.gov.tr. Germany maps
  // to Diyanet by country; the Nordics map to MWL, so we force the Diyanet
  // method directly here to validate the night-portion estimate itself.
  group('Diyanet night-portion ≈ official diyanet.gov.tr', () {
    final cities = <(String, double, double, int, int, int)>[
      ('Berlin', 52.5200, 13.4050, 2, hm(3, 12), hm(22, 57)),
      ('Amsterdam', 52.3676, 4.9041, 2, hm(3, 49), hm(23, 29)),
      ('Copenhagen', 55.6761, 12.5683, 2, hm(3, 5), hm(23, 13)),
      ('Stockholm', 59.3293, 18.0686, 2, hm(2, 23), hm(23, 12)),
      ('Oslo', 59.9139, 10.7522, 2, hm(2, 51), hm(23, 47)),
      ('Helsinki', 60.1699, 24.9384, 3, hm(2, 59), hm(23, 49)),
    ];
    for (final c in cities) {
      test('${c.$1} summer Fajr/Isha within minutes of official', () {
        final t = adhan.calculatePrayerTimes(
          latitude: c.$2,
          longitude: c.$3,
          date: summer,
          method: CalculationMethod.turkeyDiyanet,
          madhab: Madhab.nonHanafi,
        );
        final f0 = mins(t.fajr, c.$4), i0 = mins(t.isha, c.$4);
        print('${c.$1.padRight(11)} ours ${fmt(f0)}/${fmt(i0)}  '
            'official ${fmt(c.$5)}/${fmt(c.$6)}');
        close(f0, c.$5, 10, '${c.$1} Fajr');
        close(i0, c.$6, 6, '${c.$1} Isha');
      });
    }
    test('Berlin winter (real twilight) NOT high-lat adjusted', () {
      final r = compute(const Locale('de', 'DE'), 52.5200, 13.4050, winter, 1);
      print('Berlin winter  Fajr ${fmt(r.fajr)} Isha ${fmt(r.isha)}');
      close(r.fajr, hm(6, 7), 5, 'Berlin winter Fajr');
    });
  });

  // ---- NETHERLANDS ----
  group('Netherlands → MWL + angle-based', () {
    test('Amsterdam summer is sane (not 01:xx)', () {
      final r = compute(const Locale('nl', 'NL'), 52.3676, 4.9041, summer, 2);
      print('Amsterdam  method=${r.method.name}  Fajr ${fmt(r.fajr)} '
          'Isha ${fmt(r.isha)}');
      expect(r.method, CalculationMethod.muslimWorldLeague);
      // The bug produced Fajr ~01:43; angle-based gives ~03:10.
      expect(r.fajr > hm(2, 30) && r.fajr < hm(3, 40), isTrue,
          reason: 'Amsterdam Fajr ${fmt(r.fajr)} should be ~03:10');
    });
  });

  // ---- FINLAND ----
  group('Finland → MWL + angle-based', () {
    test('Helsinki summer Isha ≈ aladhan angle 00:17; Fajr sane', () {
      final r = compute(const Locale('fi', 'FI'), 60.1699, 24.9384, summer, 3);
      print('Helsinki  method=${r.method.name}  Fajr ${fmt(r.fajr)} '
          'Sun ${fmt(r.sunrise)} Isha ${fmt(r.isha)}');
      expect(r.method, CalculationMethod.muslimWorldLeague);
      // Isha matches aladhan "Angle Based" (00:17) to the minute.
      close(r.isha, hm(0, 17), 8, 'Helsinki Isha');
      // Fajr no longer the 01:2x midnight bug; angle-based ≈ 02:25.
      expect(r.fajr > hm(2, 0) && r.fajr < hm(3, 0), isTrue,
          reason: 'Helsinki Fajr ${fmt(r.fajr)} should be ~02:25');
    });
    test('Helsinki winter normal', () {
      final r = compute(const Locale('fi', 'FI'), 60.1699, 24.9384, winter, 2);
      print('Helsinki winter  Fajr ${fmt(r.fajr)} Isha ${fmt(r.isha)}');
      close(r.fajr, hm(6, 36), 6, 'Helsinki winter Fajr');
    });
  });
}
