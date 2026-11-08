import 'package:digitalminaret/features/prayer_alarm/domain/alarm_config.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/night_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A "normal" winter night: Maghrib 18:00, Fajr next day 06:00 (12h night),
  // Shuruq 07:30. Chosen so the fractions land on round clock values.
  NightWindow normalNight() => NightWindow(
        maghrib: DateTime(2026, 1, 10, 18, 0),
        fajrNext: DateTime(2026, 1, 11, 6, 0),
        shuruq: DateTime(2026, 1, 11, 7, 30),
      );

  group('night length & fractions', () {
    test('length is Fajr_next - Maghrib across midnight', () {
      expect(normalNight().length, const Duration(hours: 12));
    });

    test('last half / third / sixth start at the right instants', () {
      final n = normalNight();
      // T = 12h. half=+6h=00:00, third=+8h=02:00, sixth=+10h=04:00.
      expect(n.lastHalfStart, DateTime(2026, 1, 11, 0, 0));
      expect(n.lastThirdStart, DateTime(2026, 1, 11, 2, 0));
      expect(n.lastSixthStart, DateTime(2026, 1, 11, 4, 0));
    });

    test('fractions are ordered half < third < sixth < fajr', () {
      final n = normalNight();
      expect(n.lastHalfStart.isBefore(n.lastThirdStart), isTrue);
      expect(n.lastThirdStart.isBefore(n.lastSixthStart), isTrue);
      expect(n.lastSixthStart.isBefore(n.fajrNext), isTrue);
    });
  });

  group('tahajjud before-Fajr presets', () {
    test('ring 40 and 20 minutes before Fajr', () {
      final n = normalNight();
      expect(tahajjudPresetTime(TahajjudPreset.beforeFajr40, n),
          DateTime(2026, 1, 11, 5, 20));
      expect(tahajjudPresetTime(TahajjudPreset.beforeFajr20, n),
          DateTime(2026, 1, 11, 5, 40));
    });

    test('a saved config resolves to the same instant', () {
      const config = AlarmConfig(
        kind: AlarmKind.tahajjud,
        tahajjudPreset: TahajjudPreset.beforeFajr20,
      );
      expect(config.resolveFireTime(normalNight()),
          DateTime(2026, 1, 11, 5, 40));
    });
  });

  group('tahajjud custom bounds', () {
    test('earliest = last half start, latest = Fajr - 15min', () {
      final n = normalNight();
      expect(n.tahajjudCustomEarliest, DateTime(2026, 1, 11, 0, 0));
      expect(n.tahajjudCustomLatest, DateTime(2026, 1, 11, 5, 45));
    });

    test('clamp pulls below-range value up to earliest', () {
      final n = normalNight();
      expect(
        n.clampTahajjudCustom(DateTime(2026, 1, 10, 22, 0)),
        n.tahajjudCustomEarliest,
      );
    });

    test('clamp pushes above-range value down to latest', () {
      final n = normalNight();
      expect(
        n.clampTahajjudCustom(DateTime(2026, 1, 11, 5, 59)),
        n.tahajjudCustomLatest,
      );
    });

    test('clamp leaves an in-range value untouched', () {
      final n = normalNight();
      final inRange = DateTime(2026, 1, 11, 3, 0);
      expect(n.clampTahajjudCustom(inRange), inRange);
    });
  });

  group('sabah bounds', () {
    test('latest = Shuruq - 15min, earliest = Fajr', () {
      final n = normalNight();
      expect(n.sabahLatest, DateTime(2026, 1, 11, 7, 15));
      expect(n.sabahCustomEarliest, DateTime(2026, 1, 11, 6, 0));
    });

    test('preset 30min before shuruq', () {
      final n = normalNight();
      expect(
        n.sabahPresetTime(const Duration(minutes: 30)),
        DateTime(2026, 1, 11, 7, 0),
      );
    });

    test('preset never crosses the 15-min guard', () {
      final n = normalNight();
      // 10 min before shuruq is inside the guard -> collapses to sabahLatest.
      expect(
        n.sabahPresetTime(const Duration(minutes: 10)),
        n.sabahLatest,
      );
    });

    test('sabah clamp respects both ends', () {
      final n = normalNight();
      expect(
        n.clampSabahCustom(DateTime(2026, 1, 11, 5, 0)),
        n.sabahCustomEarliest,
      );
      expect(
        n.clampSabahCustom(DateTime(2026, 1, 11, 7, 25)),
        n.sabahLatest,
      );
    });
  });

  group('edge cases', () {
    test('short summer night still produces a usable tahajjud window', () {
      // 4-hour night: Maghrib 22:30, Fajr 02:30, Shuruq 03:30.
      final n = NightWindow(
        maghrib: DateTime(2026, 6, 21, 22, 30),
        fajrNext: DateTime(2026, 6, 22, 2, 30),
        shuruq: DateTime(2026, 6, 22, 3, 30),
      );
      // half = +2h = 00:30, Fajr-15 = 02:15. Window 00:30..02:15 is valid.
      expect(n.hasTahajjudCustomWindow, isTrue);
      expect(n.tahajjudCustomEarliest, DateTime(2026, 6, 22, 0, 30));
      expect(n.tahajjudCustomLatest, DateTime(2026, 6, 22, 2, 15));
    });

    test('extremely short night collapses the tahajjud custom window', () {
      // 20-minute night: half start is 10 min in, Fajr-15 is before that.
      final n = NightWindow(
        maghrib: DateTime(2026, 6, 21, 23, 0),
        fajrNext: DateTime(2026, 6, 21, 23, 20),
        shuruq: DateTime(2026, 6, 21, 23, 50),
      );
      expect(n.hasTahajjudCustomWindow, isFalse);
      expect(n.clampTahajjudCustom(DateTime(2026, 6, 21, 23, 10)), isNull);
    });

    test('sabah window collapses when Fajr-to-Shuruq < 15min', () {
      final n = NightWindow(
        maghrib: DateTime(2026, 6, 21, 23, 0),
        fajrNext: DateTime(2026, 6, 22, 1, 0),
        shuruq: DateTime(2026, 6, 22, 1, 10),
      );
      expect(n.hasSabahWindow, isFalse);
      expect(n.clampSabahCustom(DateTime(2026, 6, 22, 1, 5)), isNull);
    });

    test('asserts when fajrNext is not after maghrib', () {
      expect(
        () => NightWindow(
          maghrib: DateTime(2026, 1, 10, 18, 0),
          fajrNext: DateTime(2026, 1, 10, 17, 0),
          shuruq: DateTime(2026, 1, 11, 7, 0),
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
