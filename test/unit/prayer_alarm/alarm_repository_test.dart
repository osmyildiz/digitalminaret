import 'package:digitalminaret/features/prayer_alarm/data/alarm_repository.dart';
import 'package:digitalminaret/features/prayer_alarm/domain/alarm_config.dart';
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

  test('round-trips the requireWalk flag', () async {
    final r = await repo();
    await r.saveSabah(const AlarmConfig(
      kind: AlarmKind.sabah,
      sabahBeforeShuruq: Duration(minutes: 30),
      requireWalk: false,
    ));
    final loaded = await r.getSabah();
    expect(loaded!.requireWalk, isFalse);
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
}
