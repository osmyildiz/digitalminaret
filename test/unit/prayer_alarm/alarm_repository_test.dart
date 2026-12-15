import 'package:digitalminaret/core/enums/prayer_type.dart';
import 'package:digitalminaret/features/prayer_alarm/data/alarm_repository.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/alarm_config.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/prayer_time_alarm_config.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/sahur_alarm_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AlarmRepository> repo() async =>
      AlarmRepository(sharedPreferences: await SharedPreferences.getInstance());

  test('returns null before anything is saved', () async {
    final r = await repo();
    expect(await r.getTahajjud(), isNull);
    expect(await r.getSabah(), isNull);
  });

  test('round-trips a tahajjud preset config', () async {
    final r = await repo();
    await r.saveTahajjud(const AlarmConfig(
      kind: AlarmKind.tahajjud,
      tahajjudPreset: TahajjudPreset.lastThird,
      requiredSteps: 30,
    ));
    final loaded = await r.getTahajjud();
    expect(loaded, isNotNull);
    expect(loaded!.kind, AlarmKind.tahajjud);
    expect(loaded.tahajjudPreset, TahajjudPreset.lastThird);
    expect(loaded.effectiveRequiredSteps, 30);
    // Unspecified days defaults to every day, and round-trips as such.
    expect(loaded.days, kEveryDay);
  });

  test('round-trips selected weekdays', () async {
    final r = await repo();
    await r.saveTahajjud(const AlarmConfig(
      kind: AlarmKind.tahajjud,
      tahajjudPreset: TahajjudPreset.lastSixth,
      days: {DateTime.monday, DateTime.friday, DateTime.sunday},
    ));
    final loaded = await r.getTahajjud();
    expect(loaded!.days, {DateTime.monday, DateTime.friday, DateTime.sunday});
    expect(loaded.isEveryDay, isFalse);
  });

  test('round-trips the dismiss mission', () async {
    final r = await repo();
    for (final m in DismissMission.values) {
      await r.saveSabah(AlarmConfig(
        kind: AlarmKind.sabah,
        sabahBeforeShuruq: const Duration(minutes: 30),
        mission: m,
      ));
      expect((await r.getSabah())!.mission, m);
    }
  });

  test('a saved walkToDismiss flag still loads as the walk mission',
      () async {
    SharedPreferences.setMockInitialValues({
      'prayer_alarm.sabah':
          '{"enabled":true,"sabahBeforeShuruqMinutes":30,'
              '"walkToDismiss":true}',
    });
    final loaded = await (await repo()).getSabah();
    expect(loaded!.mission, DismissMission.walk);
  });

  test('walking is off by default, also for configs saved when it was on',
      () async {
    expect(const AlarmConfig(kind: AlarmKind.sabah).mission,
        DismissMission.none);
    SharedPreferences.setMockInitialValues({
      'prayer_alarm.tahajjud':
          '{"enabled":true,"tahajjudPreset":"lastThird","requireWalk":true}',
    });
    final loaded = await (await repo()).getTahajjud();
    expect(loaded!.mission, DismissMission.none);
  });

  test('round-trips a custom tahajjud time', () async {
    final r = await repo();
    final custom = DateTime(2026, 1, 11, 3, 30);
    await r.saveTahajjud(AlarmConfig(
      kind: AlarmKind.tahajjud,
      tahajjudPreset: TahajjudPreset.custom,
      customTime: custom,
    ));
    final loaded = await r.getTahajjud();
    expect(loaded!.tahajjudPreset, TahajjudPreset.custom);
    expect(loaded.customTime, custom);
  });

  test('round-trips a before-Fajr tahajjud preset', () async {
    final r = await repo();
    await r.saveTahajjud(const AlarmConfig(
      kind: AlarmKind.tahajjud,
      tahajjudPreset: TahajjudPreset.beforeFajr40,
    ));
    final loaded = await r.getTahajjud();
    expect(loaded!.tahajjudPreset, TahajjudPreset.beforeFajr40);
  });

  test('round-trips a sabah preset offset', () async {
    final r = await repo();
    await r.saveSabah(const AlarmConfig(
      kind: AlarmKind.sabah,
      sabahBeforeShuruq: Duration(minutes: 45),
    ));
    final loaded = await r.getSabah();
    expect(loaded!.kind, AlarmKind.sabah);
    expect(loaded.sabahBeforeShuruq, const Duration(minutes: 45));
    expect(loaded.effectiveRequiredSteps, kDefaultSabahSteps);
  });

  test('clear removes both alarms', () async {
    final r = await repo();
    await r.saveSabah(const AlarmConfig(
      kind: AlarmKind.sabah,
      sabahBeforeShuruq: Duration(minutes: 30),
    ));
    await r.clear();
    expect(await r.getSabah(), isNull);
  });

  test('round-trips the prayer-time alarm config', () async {
    final r = await repo();
    expect(await r.getPrayerTimes(), isNull);
    await r.savePrayerTimes(const PrayerTimeAlarmConfig(
      enabled: true,
      prayers: {PrayerType.fajr, PrayerType.isha},
      minutesBefore: 10,
    ));
    final loaded = await r.getPrayerTimes();
    expect(loaded!.enabled, isTrue);
    expect(loaded.prayers, {PrayerType.fajr, PrayerType.isha});
    expect(loaded.minutesBefore, 10);
    await r.clear();
    expect(await r.getPrayerTimes(), isNull);
  });

  test('round-trips the sahur alarm and clears it', () async {
    final r = await repo();
    expect(await r.getSahur(), isNull);
    await r.saveSahur(const SahurAlarmConfig(
      enabled: true,
      minutesBefore: 60,
      mission: DismissMission.dhikr,
    ));
    final loaded = await r.getSahur();
    expect(loaded!.enabled, isTrue);
    expect(loaded.minutesBefore, 60);
    expect(loaded.mission, DismissMission.dhikr);
    await r.clear();
    expect(await r.getSahur(), isNull);
  });
}
