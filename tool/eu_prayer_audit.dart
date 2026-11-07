// One-off diagnostic: compare what OUR adhan config produces for European
// cities against candidate calculation methods + high-latitude rules.
//
// Run from project root:  dart run tool/eu_prayer_audit.dart
//
// Not shipped. Used to build the "Europe prayer-time accuracy" report.
// ignore_for_file: avoid_print

import 'package:adhan/adhan.dart';

class City {
  final String name;
  final String cc;
  final double lat;
  final double lng;
  final int summerOffset; // UTC offset hours in late June (DST)
  final int winterOffset; // UTC offset hours in late December
  const City(this.name, this.cc, this.lat, this.lng, this.summerOffset,
      this.winterOffset);
}

const cities = <City>[
  City('Istanbul', 'TR', 41.0082, 28.9784, 3, 3),
  City('Paris', 'FR', 48.8566, 2.3522, 2, 1),
  City('Marseille', 'FR', 43.2965, 5.3698, 2, 1),
  City('Strasbourg', 'FR', 48.5734, 7.7521, 2, 1),
  City('London', 'GB', 51.5074, -0.1278, 1, 0),
  City('Amsterdam', 'NL', 52.3676, 4.9041, 2, 1),
  City('Koln', 'DE', 50.9375, 6.9603, 2, 1),
  City('Berlin', 'DE', 52.5200, 13.4050, 2, 1),
  City('Munich', 'DE', 48.1351, 11.5820, 2, 1),
  City('Hamburg', 'DE', 53.5511, 9.9937, 2, 1),
  City('Stockholm', 'SE', 59.3293, 18.0686, 2, 1),
  City('Oslo', 'NO', 59.9139, 10.7522, 2, 1),
  City('Helsinki', 'FI', 60.1699, 24.9384, 3, 2),
];

CalculationParameters paramsFor(String key) {
  switch (key) {
    case 'turkey':
      return CalculationMethod.turkey.getParameters();
    case 'mwl':
      return CalculationMethod.muslim_world_league.getParameters();
    case 'isna':
      return CalculationMethod.north_america.getParameters();
    case 'egyptian':
      return CalculationMethod.egyptian.getParameters();
    case 'moonsighting':
      return CalculationMethod.moon_sighting_committee.getParameters();
    case 'uoif12':
      final p = CalculationMethod.other.getParameters();
      p.fajrAngle = 12.0;
      p.ishaAngle = 12.0;
      return p;
    case 'gmp18_17':
      // Grande Mosquee de Paris angle variant
      final p = CalculationMethod.other.getParameters();
      p.fajrAngle = 18.0;
      p.ishaAngle = 17.0;
      return p;
    default:
      throw ArgumentError('unknown method $key');
  }
}

String hm(DateTime utc, int offsetHours) {
  final t = utc.toUtc().add(Duration(hours: offsetHours));
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

void row(String label, PrayerTimes pt, int off, {PrayerTimes? hanafi}) {
  final asrShafi = hm(pt.asr, off);
  final asrHanafi = hanafi != null ? hm(hanafi.asr, off) : '';
  final asr = hanafi != null ? '$asrShafi/$asrHanafi' : asrShafi;
  print('  ${label.padRight(16)} '
      'Fajr ${hm(pt.fajr, off)}  '
      'Sun ${hm(pt.sunrise, off)}  '
      'Dhuhr ${hm(pt.dhuhr, off)}  '
      'Asr(S/H) ${asr.padRight(11)}  '
      'Maghrib ${hm(pt.maghrib, off)}  '
      'Isha ${hm(pt.isha, off)}');
}

PrayerTimes compute(City c, DateComponents date, String method,
    {Madhab madhab = Madhab.shafi,
    HighLatitudeRule hlr = HighLatitudeRule.middle_of_the_night}) {
  final p = paramsFor(method);
  p.madhab = madhab;
  p.highLatitudeRule = hlr;
  return PrayerTimes(Coordinates(c.lat, c.lng), date, p);
}

void main() {
  final summer = DateComponents(2026, 6, 28);
  final winter = DateComponents(2026, 12, 21);

  for (final season in ['SUMMER 2026-06-28', 'WINTER 2026-12-21']) {
    final date = season.startsWith('SUMMER') ? summer : winter;
    print('\n========================================================');
    print('  $season');
    print('========================================================');
    for (final c in cities) {
      final off = season.startsWith('SUMMER') ? c.summerOffset : c.winterOffset;
      print('\n${c.name} (${c.cc})  lat ${c.lat}  UTC+$off');
      for (final m in ['turkey', 'mwl', 'isna', 'egyptian', 'uoif12',
        'gmp18_17', 'moonsighting']) {
        final shafi = compute(c, date, m);
        final hanafi = compute(c, date, m, madhab: Madhab.hanafi);
        row(m, shafi, off, hanafi: hanafi);
      }
      // High-latitude rule sweep (MWL) for northern cities.
      if (c.lat >= 50) {
        print('  -- high-lat rule sweep (MWL, Shafi) --');
        for (final hlr in HighLatitudeRule.values) {
          final pt = compute(c, date, 'mwl', hlr: hlr);
          row('mwl/${hlr.name}', pt, off);
        }
      }
    }
  }
}
