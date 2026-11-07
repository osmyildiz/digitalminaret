import 'package:digitalminaret/features/prayer_alarm/application/snooze_engine.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/alarm_config.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_support/fakes/fake_date_time_provider.dart';

void main() {
  late FakeDateTimeProvider clock;
  late SnoozeEngine engine;

  // Tahajjud deadline = Fajr. Sabah deadline = Shuruq.
  final fajr = DateTime(2026, 1, 11, 6, 0);
  final shuruq = DateTime(2026, 1, 11, 7, 30);

  setUp(() {
    clock = FakeDateTimeProvider(DateTime(2026, 1, 11, 4, 0));
    engine = SnoozeEngine(dateTimeProvider: clock);
  });

  group('requestSnooze — granted intervals', () {
    test('free snooze gives 5 minutes when far from deadline', () {
      // 2h before Fajr.
      final out = engine.requestSnooze(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        snoozeCount: 0,
      );
      expect(out.result, SnoozeResult.granted);
      expect(out.interval, const Duration(minutes: 5));
      expect(out.nextFireTime, DateTime(2026, 1, 11, 4, 5));
    });

    test('interval is capped to remaining - LOCKDOWN near the edge', () {
      // 13 min before Fajr: headroom = 13 - 10 = 3 min < 5 min.
      clock.setNow(DateTime(2026, 1, 11, 5, 47));
      final out = engine.requestSnooze(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        snoozeCount: 0,
      );
      expect(out.result, SnoozeResult.granted);
      expect(out.interval, const Duration(minutes: 3));
    });

    test('after 3 snoozes the interval drops to 1 minute', () {
      final out = engine.requestSnooze(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        snoozeCount: 3,
      );
      expect(out.result, SnoozeResult.granted);
      expect(out.interval, const Duration(minutes: 1));
    });
  });

  group('requestSnooze — denied & handoff', () {
    test('snooze denied inside LOCKDOWN (10 min)', () {
      clock.setNow(DateTime(2026, 1, 11, 5, 51)); // 9 min left
      final out = engine.requestSnooze(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        snoozeCount: 0,
      );
      expect(out.result, SnoozeResult.denied);
    });

    test('exactly at LOCKDOWN boundary is denied', () {
      clock.setNow(DateTime(2026, 1, 11, 5, 50)); // exactly 10 min
      final out = engine.requestSnooze(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        snoozeCount: 0,
      );
      expect(out.result, SnoozeResult.denied);
    });

    test('tahajjud at/after Fajr hands off', () {
      clock.setNow(fajr);
      final out = engine.requestSnooze(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        snoozeCount: 0,
      );
      expect(out.result, SnoozeResult.handoff);
    });

    test('sabah past Shuruq is simply denied (no handoff)', () {
      clock.setNow(DateTime(2026, 1, 11, 7, 31));
      final out = engine.requestSnooze(
        kind: AlarmKind.sabah,
        deadline: shuruq,
        snoozeCount: 0,
      );
      expect(out.result, SnoozeResult.denied);
    });
  });

  group('currentLevel — escalation', () {
    test('normal when far out', () {
      final lvl = engine.currentLevel(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        userStanding: false,
      );
      expect(lvl, EscalationLevel.normal);
    });

    test('lockdown between ALERT and LOCKDOWN margins', () {
      clock.setNow(DateTime(2026, 1, 11, 5, 53)); // 7 min left
      final lvl = engine.currentLevel(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        userStanding: false,
      );
      expect(lvl, EscalationLevel.lockdown);
    });

    test('emergency within ALERT when not standing', () {
      clock.setNow(DateTime(2026, 1, 11, 5, 56)); // 4 min left
      final lvl = engine.currentLevel(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        userStanding: false,
      );
      expect(lvl, EscalationLevel.emergency);
    });

    test('standing user inside ALERT does not trigger emergency', () {
      clock.setNow(DateTime(2026, 1, 11, 5, 56)); // 4 min left
      final lvl = engine.currentLevel(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        userStanding: true,
      );
      expect(lvl, EscalationLevel.lockdown);
    });

    test('tahajjud at Fajr is ended', () {
      clock.setNow(fajr);
      final lvl = engine.currentLevel(
        kind: AlarmKind.tahajjud,
        deadline: fajr,
        userStanding: false,
      );
      expect(lvl, EscalationLevel.ended);
    });

    test('sabah never reports ended (no Fajr kill)', () {
      clock.setNow(DateTime(2026, 1, 11, 7, 40)); // past Shuruq
      final lvl = engine.currentLevel(
        kind: AlarmKind.sabah,
        deadline: shuruq,
        userStanding: false,
      );
      expect(lvl, EscalationLevel.emergency);
    });
  });
}
