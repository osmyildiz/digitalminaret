import 'dart:ui';

import '../enums/calculation_method.dart';
import '../enums/madhab.dart';

class LocaleDefaults {
  /// Returns the best matching app locale code for the given platform locale.
  /// Falls back to 'en' if no match is found.
  static String resolveAppLocale(Locale platformLocale) {
    const supported = {
      'en', 'tr', 'ar', 'ur', 'id', 'fa', 'fr', 'ja',
    };
    final lang = platformLocale.languageCode;
    if (supported.contains(lang)) {
      return lang;
    }
    // Malay speakers can understand Indonesian
    if (lang == 'ms') {
      return 'id';
    }
    // Dari (Pashto region) falls back to Farsi
    if (lang == 'ps' || lang == 'prs') {
      return 'fa';
    }
    return 'en';
  }

  /// Returns the most appropriate Asr madhab for the given locale.
  ///
  /// Only South Asia (and the Urdu-speaking diaspora) publishes the *Hanafi*
  /// Asr (≈1h later) by convention. Turkey/Diyanet, the Arab world and Central
  /// Asia are Hanafi in fiqh but their timetables use the *standard* (first
  /// shadow) Asr — so everyone else defaults to non-Hanafi.
  static Madhab resolveMadhab(Locale platformLocale) {
    final country = platformLocale.countryCode?.toUpperCase() ?? '';
    switch (country) {
      case 'PK':
      case 'IN':
      case 'BD':
      case 'AF':
        return Madhab.hanafi;
    }
    if (platformLocale.languageCode == 'ur') {
      return Madhab.hanafi;
    }
    return Madhab.nonHanafi;
  }

  /// Returns the most appropriate calculation method for the given locale.
  static CalculationMethod resolveCalculationMethod(Locale platformLocale) {
    final lang = platformLocale.languageCode;
    final country = platformLocale.countryCode?.toUpperCase() ?? '';

    // Country-specific overrides first (more precise)
    switch (country) {
      case 'TR':
        return CalculationMethod.turkeyDiyanet;
      // France: UOIF (12°/12°) is the de-facto national standard (Mawaqit,
      // UOIF paper calendars). adhan has no France preset; we synthesise it.
      case 'FR':
        return CalculationMethod.franceUoif;
      // Germany / Austria / Switzerland: large Turkish-origin community follows
      // DİTİB = Diyanet. The nearest-day freeze (auto high-lat rule) reproduces
      // the official DİTİB European calendar in summer.
      case 'DE':
      case 'AT':
      case 'CH':
        return CalculationMethod.turkeyDiyanet;
      // Rest of Europe (incl. high-latitude Nordics): Muslim World League is the
      // dominant standard; auto high-lat rule applies the angle-based estimate.
      case 'GB':
      case 'IE':
      case 'NL':
      case 'BE':
      case 'LU':
      case 'SE':
      case 'NO':
      case 'DK':
      case 'FI':
      case 'IS':
      case 'IT':
      case 'ES':
      case 'PT':
      case 'PL':
      case 'CZ':
      case 'AL':
      case 'XK':
      case 'BA':
      case 'MK':
        return CalculationMethod.muslimWorldLeague;
      case 'SA':
      case 'QA':
      case 'BH':
      case 'KW':
      case 'OM':
      case 'YE':
        return CalculationMethod.ummAlQura;
      case 'AE':
        return CalculationMethod.dubai;
      case 'PK':
      case 'IN':
      case 'BD':
      case 'AF':
      case 'NP':
      case 'LK':
        return CalculationMethod.karachi;
      case 'ID':
      case 'MY':
      case 'SG':
      case 'BN':
      case 'TH':
      case 'PH':
      case 'MM':
        return CalculationMethod.singapore;
      case 'IR':
      case 'TJ':
        return CalculationMethod.tehran;
      case 'EG':
      case 'LY':
      case 'SD':
        return CalculationMethod.egyptian;
      case 'US':
      case 'CA':
        return CalculationMethod.isna;
      case 'DZ':
      case 'TN':
      case 'MA':
      case 'SN':
      case 'ML':
      case 'CI':
      case 'GN':
        return CalculationMethod.muslimWorldLeague;
      // Japan, Korea, China, Taiwan, Mongolia, Russia and most non-Muslim
      // East/North Asia default to Muslim World League — the method most
      // commonly used by the Japan Muslim Association, Tokyo Camii and
      // similar communities in the region.
      case 'JP':
      case 'KR':
      case 'CN':
      case 'TW':
      case 'HK':
      case 'MN':
      case 'RU':
      case 'KZ':
      case 'UZ':
      case 'KG':
      case 'TM':
      case 'AZ':
        return CalculationMethod.muslimWorldLeague;
    }

    // Language-based fallback
    switch (lang) {
      case 'tr':
        return CalculationMethod.turkeyDiyanet;
      case 'ar':
        return CalculationMethod.ummAlQura;
      case 'ur':
        return CalculationMethod.karachi;
      case 'id':
      case 'ms':
        return CalculationMethod.singapore;
      case 'fa':
      case 'ps':
      case 'prs':
        return CalculationMethod.tehran;
      case 'fr':
        return CalculationMethod.muslimWorldLeague;
      case 'ja':
        return CalculationMethod.muslimWorldLeague;
      default:
        return CalculationMethod.isna;
    }
  }
}
