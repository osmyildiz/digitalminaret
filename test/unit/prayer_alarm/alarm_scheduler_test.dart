import 'package:digitalminaret/core/enums/prayer_type.dart';
import 'package:digitalminaret/features/prayer_alarm/application/alarm_scheduler.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/alarm_config.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/prayer_time_alarm_config.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_support/fakes/fake_date_time_provider.dart';

/// Deterministic prayer times: every day has Fajr 06:00, Sunrise 07:30,
/// Maghrib 18:00. So each Shariah night is 18:00 → next-day 06:00 (12h).
PrayerDayTimes _timesFor(DateTime date) => PrayerDayTimes(
      fajr: DateTime(date.year, date.month, date.day, 6, 0),
      sunrise: DateTime(date.year, date.month, date.day, 7, 30),
      maghrib: DateTime(date.year, date.month, date.day, 18, 0),
    );

/// Fajr 06:00, Dhuhr 12:30, Asr 15:30, Maghrib 18:00, Isha 19:30 every day.
Map<PrayerType, DateTime> _allTimesFor(DateTime d) => {
      PrayerType.fajr: DateTime(d.year, d.month, d.day, 6, 0),
      PrayerType.dhuhr: DateTime(d.year, d.month, d.day, 12, 30),
      PrayerType.asr: DateTime(d.year, d.month, d.day, 15, 30),
      PrayerType.maghrib: DateTime(d.year, d.month, d.day, 18, 0),
      PrayerType.isha: DateTime(d.year, d.month, d.day, 19, 30),
    };

void main() {
  late FakeDateTimeProvider clock;
  late AlarmScheduler scheduler;

  setUp(() {
    // Noon on Jan 10 2026 (a Saturday) — before tonight's Maghrib.
    clock = FakeDateTimeProvider(DateTime(2026, 1, 10, 12, 0));
    scheduler = AlarmScheduler(
      plugin: FlutterLocalNotificationsPlugin(),
      dateTimeProvider: clock,
    );
  });

  test('buildNight spans Maghrib to next-day Fajr/Shuruq', () {
    final n = AlarmScheduler.buildNight(DateTime(2026, 1, 10), _timesFor);
    expect(n.maghrib, DateTime(2026, 1, 10, 18, 0));
    expect(n.fajrNext, DateTime(2026, 1, 11, 6, 0));
    expect(n.shuruq, DateTime(2026, 1, 11, 7, 30));
  });

  test('every-day plans maxPerKind occurrences of each alarm', () {
    final plan = scheduler.plan(
      tahajjud: const AlarmConfig(
        kind: AlarmKind.tahajjud,
        tahajjudPreset: TahajjudPreset.lastThird,
      ),
      sabah: const AlarmConfig(
        kind: AlarmKind.sabah,
        sabahBeforeShuruq: Duration(minutes: 30),
      ),
      timesFor: _timesFor,
    );
    // every day selected → 3 (maxPerKind) of each kind.
    expect(plan.where((p) => p.kind == AlarmKind.tahajjud).length, 3);
    expect(plan.where((p) => p.kind == AlarmKind.sabah).length, 3);

    final tahajjud = plan.where((p) => p.kind == AlarmKind.tahajjud).toList();
    // last third = Maghrib + 2/3·12h = 18:00 + 8h = 02:00 next day.
    expect(tahajjud.first.fireTime, DateTime(2026, 1, 11, 2, 0));
    expect(tahajjud.first.deadline, DateTime(2026, 1, 11, 6, 0));

    final sabah = plan.where((p) => p.kind == AlarmKind.sabah).toList();
    // 30 min before 07:30 sunrise.
    expect(sabah.first.fireTime, DateTime(2026, 1, 11, 7, 0));
    expect(sabah.first.deadline, DateTime(2026, 1, 11, 7, 30));
  });

  test('day-of-week selection only schedules chosen weekdays', () {
    // Tahajjud only on Mondays. Fire day is the morning after each evening;
    // Jan 11 = Sunday, Jan 12 = Monday, so the first Monday fire is Jan 12.
    final plan = scheduler.plan(
      tahajjud: const AlarmConfig(
        kind: AlarmKind.tahajjud,
        tahajjudPreset: TahajjudPreset.lastThird,
        days: {DateTime.monday},
      ),
      sabah: const AlarmConfig(kind: AlarmKind.sabah, enabled: false),
      timesFor: _timesFor,
    );
    expect(plan, isNotEmpty);
    expect(
      plan.every((p) => p.fireTime.weekday == DateTime.monday),
      isTrue,
    );
    expect(plan.first.fireTime, DateTime(2026, 1, 12, 2, 0));
  });

  test('drops alarms whose fire time has already passed', () {
    // 03:00 — tonight's last-third (02:00, belonging to the night that began
    // on Jan 9) has passed, but the night starting Jan 10 evening is future.
    clock.setNow(DateTime(2026, 1, 10, 3, 0));
    final plan = scheduler.plan(
      tahajjud: const AlarmConfig(
        kind: AlarmKind.tahajjud,
        tahajjudPreset: TahajjudPreset.lastThird,
      ),
      sabah: const AlarmConfig(kind: AlarmKind.sabah, enabled: false),
      timesFor: _timesFor,
    );
    // Sabah disabled; only future tahajjud alarms remain.
    expect(plan.every((p) => p.kind == AlarmKind.tahajjud), isTrue);
    expect(plan.every((p) => p.fireTime.isAfter(clock.now())), isTrue);
    expect(plan, isNotEmpty);
  });

  test('disabled alarms are not planned', () {
    final plan = scheduler.plan(
      tahajjud: const AlarmConfig(kind: AlarmKind.tahajjud, enabled: false),
      sabah: const AlarmConfig(kind: AlarmKind.sabah, enabled: false),
      timesFor: _timesFor,
    );
    expect(plan, isEmpty);
  });

  test('uses per-kind required steps in the planned alarm', () {
    final plan = scheduler.plan(
      tahajjud: const AlarmConfig(
        kind: AlarmKind.tahajjud,
        tahajjudPreset: TahajjudPreset.lastHalf,
        requiredSteps: 25,
      ),
      sabah: const AlarmConfig(
        kind: AlarmKind.sabah,
        sabahBeforeShuruq: Duration(minutes: 20),
        requiredSteps: 35,
      ),
      timesFor: _timesFor,
    );
    expect(
      plan.firstWhere((p) => p.kind == AlarmKind.tahajjud).requiredSteps,
      25,
    );
    expect(
      plan.firstWhere((p) => p.kind == AlarmKind.sabah).requiredSteps,
      35,
    );
  });

  test('dismiss mission propagates from config into planned alarms', () {
    final plan = scheduler.plan(
      tahajjud: const AlarmConfig(
        kind: AlarmKind.tahajjud,
        tahajjudPreset: TahajjudPreset.lastThird,
        mission: DismissMission.dhikr,
      ),
      sabah: const AlarmConfig(
        kind: AlarmKind.sabah,
        sabahBeforeShuruq: Duration(minutes: 30),
        mission: DismissMission.walk,
      ),
      timesFor: _timesFor,
    );
    expect(
      plan.firstWhere((p) => p.kind == AlarmKind.tahajjud).mission,
      DismissMission.dhikr,
    );
    expect(
      plan.firstWhere((p) => p.kind == AlarmKind.sabah).mission,
      DismissMission.walk,
    );
  });

  group('payload round-trip', () {
    test('PlannedAlarm payload parses back via AlarmLaunch', () {
      final deadline = DateTime(2026, 1, 11, 6, 0);
      final alarm = PlannedAlarm(
        id: 9100,
        kind: AlarmKind.tahajjud,
        fireTime: deadline,
        deadline: deadline,
        requiredSteps: 25,
        mission: DismissMission.dhikr,
      );
      final parsed = AlarmLaunch.tryParse(alarm.payload);
      expect(parsed, isNotNull);
      expect(parsed!.kind, AlarmKind.tahajjud);
      expect(parsed.requiredSteps, 25);
      expect(parsed.deadline, deadline);
      expect(parsed.id, 9100);
      expect(parsed.mission, DismissMission.dhikr);
    });

    test('old 0/1 walk flag payloads parse to none / walk', () {
      expect(
        AlarmLaunch.tryParse('prayer_alarm:sabah:123:35:9200:0')!.mission,
        DismissMission.none,
      );
      expect(
        AlarmLaunch.tryParse('prayer_alarm:sabah:123:35:9200:1')!.mission,
        DismissMission.walk,
      );
    });

    test('rejects foreign / malformed payloads', () {
      expect(AlarmLaunch.tryParse(null), isNull);
      expect(AlarmLaunch.tryParse('play_full_adhan:isha'), isNull);
      expect(AlarmLaunch.tryParse('prayer_alarm:bogus'), isNull);
      // 5-field legacy payload (no walk flag) is now rejected.
      expect(AlarmLaunch.tryParse('prayer_alarm:tahajjud:123:25:9100'), isNull);
      expect(
        AlarmLaunch.tryParse('prayer_alarm:tahajjud:notnum:25:9100:1'),
        isNull,
      );
    });
  });

  group('AlarmKit layout', () {
    test('perKind + spacing 1 gives a week of distinct, non-overlapping ids',
        () {
      final plan = scheduler.plan(
        tahajjud: const AlarmConfig(
          kind: AlarmKind.tahajjud,
          tahajjudPreset: TahajjudPreset.lastThird,
        ),
        sabah: const AlarmConfig(
          kind: AlarmKind.sabah,
          sabahBeforeShuruq: Duration(minutes: 30),
        ),
        timesFor: _timesFor,
        perKind: 7,
        occSpacing: 1,
      );
      final t = plan.where((p) => p.kind == AlarmKind.tahajjud).toList();
      final s = plan.where((p) => p.kind == AlarmKind.sabah).toList();
      expect(t.map((p) => p.id), [for (var i = 0; i < 7; i++) 9100 + i]);
      expect(s.map((p) => p.id), [for (var i = 0; i < 7; i++) 9200 + i]);
      expect(plan.map((p) => p.id).toSet().length, 14);
    });
  });

  group('prayer-time alarms', () {
    test('inactive config plans nothing', () {
      expect(
        scheduler.planPrayerTimes(
          config: const PrayerTimeAlarmConfig(
            enabled: false,
            prayers: {PrayerType.fajr},
          ),
          allTimesFor: _allTimesFor,
          days: 3,
        ),
        isEmpty,
      );
      expect(
        scheduler.planPrayerTimes(
          config: const PrayerTimeAlarmConfig(enabled: true),
          allTimesFor: _allTimesFor,
          days: 3,
        ),
        isEmpty,
      );
    });

    test('only picked prayers, future only, soonest first, with lead', () {
      // Now is 12:00 on Jan 10 → today's Fajr has passed.
      final plan = scheduler.planPrayerTimes(
        config: const PrayerTimeAlarmConfig(
          enabled: true,
          prayers: {PrayerType.fajr, PrayerType.asr},
          minutesBefore: 10,
        ),
        allTimesFor: _allTimesFor,
        days: 2,
      );
      expect(plan.map((p) => p.fireTime), [
        DateTime(2026, 1, 10, 15, 20), // Asr today
        DateTime(2026, 1, 11, 5, 50), // Fajr tomorrow
        DateTime(2026, 1, 11, 15, 20), // Asr tomorrow
      ]);
      expect(plan.map((p) => p.prayer),
          [PrayerType.asr, PrayerType.fajr, PrayerType.asr]);
    });

    test('ids are unique, stay in 9500+ and never hit the ring-screen prefix',
        () {
      final plan = scheduler.planPrayerTimes(
        config: PrayerTimeAlarmConfig(
          enabled: true,
          prayers: kAlarmablePrayers.toSet(),
        ),
        allTimesFor: _allTimesFor,
        days: 7,
      );
      final ids = plan.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.every((id) => id >= 9500 && id < 9600), isTrue);
      for (final p in plan) {
        expect(AlarmLaunch.tryParse(p.payload), isNull);
      }
    });
  });
}
