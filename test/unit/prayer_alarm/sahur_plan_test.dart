import 'package:digitalminaret/features/prayer_alarm/application/alarm_scheduler.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/alarm_config.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/sahur_alarm_config.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_support/fakes/fake_date_time_provider.dart';

DateTime _imsak(DateTime d) => DateTime(d.year, d.month, d.day, 5, 30);

// Pretend Ramadan is 2027-02-08 .. 2027-03-08.
bool _ramadan(DateTime d) =>
    !d.isBefore(DateTime(2027, 2, 8)) && d.isBefore(DateTime(2027, 3, 9));

AlarmScheduler _at(DateTime now) => AlarmScheduler(
      plugin: FlutterLocalNotificationsPlugin(),
      dateTimeProvider: FakeDateTimeProvider(now),
    );

void main() {
  const on = SahurAlarmConfig(enabled: true, minutesBefore: 45);

  test('disabled plans nothing', () {
    final plan = _at(DateTime(2027, 2, 10, 12)).planSahur(
      config: const SahurAlarmConfig(),
      imsakFor: _imsak,
      isRamadan: _ramadan,
    );
    expect(plan, isEmpty);
  });

  test('before Ramadan only Ramadan mornings are planned', () {
    final plan = _at(DateTime(2027, 2, 6, 12)).planSahur(
      config: on,
      imsakFor: _imsak,
      isRamadan: _ramadan,
    );
    expect(plan, isNotEmpty);
    expect(plan.first.fireTime, DateTime(2027, 2, 8, 4, 45));
    expect(plan.every((a) => _ramadan(a.fireTime)), isTrue);
    expect(plan.every((a) => a.kind == AlarmKind.sahur), isTrue);
  });

  test('fires lead minutes before imsak and ends at imsak', () {
    final plan = _at(DateTime(2027, 2, 10, 12)).planSahur(
      config: on.copyWith(minutesBefore: 90),
      imsakFor: _imsak,
      isRamadan: _ramadan,
    );
    expect(plan.first.fireTime, DateTime(2027, 2, 11, 4, 0));
    expect(plan.first.deadline, DateTime(2027, 2, 11, 5, 30));
  });

  test('skips a fire time already passed tonight', () {
    // 04:50 — 45-min alarm (04:45) has passed, imsak has not.
    final plan = _at(DateTime(2027, 2, 10, 4, 50)).planSahur(
      config: on,
      imsakFor: _imsak,
      isRamadan: _ramadan,
    );
    expect(plan.first.fireTime, DateTime(2027, 2, 11, 4, 45));
  });

  test('stops after the last Ramadan morning', () {
    final plan = _at(DateTime(2027, 3, 7, 12)).planSahur(
      config: on,
      imsakFor: _imsak,
      isRamadan: _ramadan,
    );
    expect(plan.map((a) => a.fireTime), [DateTime(2027, 3, 8, 4, 45)]);
  });

  test('ids live in the 9600 range with the given spacing', () {
    final plan = _at(DateTime(2027, 2, 10, 12)).planSahur(
      config: on,
      imsakFor: _imsak,
      isRamadan: _ramadan,
      perKind: 3,
      occSpacing: 20,
    );
    expect(plan.map((a) => a.id), [9600, 9620, 9640]);
  });
}
