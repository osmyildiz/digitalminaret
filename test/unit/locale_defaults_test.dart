import 'dart:ui';

import 'package:digitalminaret/core/enums/calculation_method.dart';
import 'package:digitalminaret/core/enums/madhab.dart';
import 'package:digitalminaret/core/utils/locale_defaults.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveMadhab', () {
    test('South Asia defaults to Hanafi Asr', () {
      for (final cc in ['PK', 'IN', 'BD', 'AF']) {
        expect(
          LocaleDefaults.resolveMadhab(Locale('en', cc)),
          Madhab.hanafi,
          reason: cc,
        );
      }
      expect(LocaleDefaults.resolveMadhab(const Locale('ur')), Madhab.hanafi);
    });

    test('Turkey, Arab world, US default to standard (non-Hanafi) Asr', () {
      for (final l in [
        const Locale('tr', 'TR'),
        const Locale('ar', 'SA'),
        const Locale('en', 'US'),
        const Locale('fr', 'FR'),
      ]) {
        expect(LocaleDefaults.resolveMadhab(l), Madhab.nonHanafi, reason: '$l');
      }
    });
  });

  group('resolveCalculationMethod (Europe)', () {
    test('France → UOIF, Germany → Diyanet, UK/Nordics → MWL', () {
      expect(LocaleDefaults.resolveCalculationMethod(const Locale('fr', 'FR')),
          CalculationMethod.franceUoif);
      expect(LocaleDefaults.resolveCalculationMethod(const Locale('de', 'DE')),
          CalculationMethod.turkeyDiyanet);
      expect(LocaleDefaults.resolveCalculationMethod(const Locale('en', 'GB')),
          CalculationMethod.muslimWorldLeague);
      expect(LocaleDefaults.resolveCalculationMethod(const Locale('fi', 'FI')),
          CalculationMethod.muslimWorldLeague);
    });
  });
}
