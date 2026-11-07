import 'package:digitalminaret/features/prayer_alarm/application/alarm_scheduler.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/alarm_config.dart';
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

  test('requireWalk flag propagates from config into planned alarms', () {
    final plan = scheduler.plan(
      tahajjud: const AlarmConfig(
        kind: AlarmKind.tahajjud,
        tahajjudPreset: TahajjudPreset.lastThird,
        requireWalk: false,
      ),
      sabah: const AlarmConfig(
        kind: AlarmKind.sabah,
        sabahBeforeShuruq: Duration(minutes: 30),
        requireWalk: true,
      ),
      timesFor: _timesFor,
    );
    expect(
      plan.firstWhere((p) => p.kind == AlarmKind.tahajjud).requireWalk,
      isFalse,
    );
    expect(
      plan.firstWhere((p) => p.kind == AlarmKind.sabah).requireWalk,
      isTrue,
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
        requireWalk: false,
      );
      final parsed = AlarmLaunch.tryParse(alarm.payload);
      expect(parsed, isNotNull);
      expect(parsed!.kind, AlarmKind.tahajjud);
      expect(parsed.requiredSteps, 25);
      expect(parsed.deadline, deadline);
      expect(parsed.id, 9100);
      expect(parsed.requireWalk, isFalse);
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
}
