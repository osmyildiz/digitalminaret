import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/enums/prayer_type.dart';
import '../domain/alarm_config.dart';
import '../domain/alarm_sounds.dart';
import '../domain/prayer_time_alarm_config.dart';
import '../domain/sahur_alarm_config.dart';

/// Offline persistence for the two alarm configs (SPEC §0: no server).
///
/// Stores only the user's *choices* (preset / offset / custom time / step
/// override) as JSON in SharedPreferences — never resolved instants, which
/// are recomputed from each night's [NightWindow]. Follows the same
/// injectable-SharedPreferences pattern as the app's StorageService so it is
/// unit-testable with `SharedPreferences.setMockInitialValues`.
class AlarmRepository {
  AlarmRepository({SharedPreferences? sharedPreferences})
      : _injected = sharedPreferences;

  final SharedPreferences? _injected;

  static const String _tahajjudKey = 'prayer_alarm.tahajjud';
  static const String _sabahKey = 'prayer_alarm.sabah';
  static const String _soundKey = 'prayer_alarm.sound';
  static const String _prayerTimesKey = 'prayer_alarm.prayer_times';
  static const String _sahurKey = 'prayer_alarm.sahur';

  Future<SharedPreferences> get _prefs async =>
      _injected ?? await SharedPreferences.getInstance();

  /// The chosen alarm tone (applies to both alarms). Defaults to the first
  /// catalog tone.
  Future<AlarmSound> getSound() async {
    final prefs = await _prefs;
    return alarmSoundById(prefs.getString(_soundKey));
  }

  Future<void> saveSound(String soundId) async {
    final prefs = await _prefs;
    await prefs.setString(_soundKey, soundId);
  }

  Future<void> saveTahajjud(AlarmConfig config) =>
      _save(_tahajjudKey, config);

  Future<void> saveSabah(AlarmConfig config) => _save(_sabahKey, config);

  Future<void> _save(String key, AlarmConfig config) async {
    final prefs = await _prefs;
    await prefs.setString(key, jsonEncode(_toJson(config)));
  }

  Future<AlarmConfig?> getTahajjud() =>
      _load(_tahajjudKey, AlarmKind.tahajjud);

  Future<AlarmConfig?> getSabah() => _load(_sabahKey, AlarmKind.sabah);

  Future<AlarmConfig?> _load(String key, AlarmKind kind) async {
    final prefs = await _prefs;
    final raw = prefs.getString(key);
    if (raw == null) return null;
    return _fromJson(jsonDecode(raw) as Map<String, dynamic>, kind);
  }

  /// The optional prayer-time alarm; null when the user never set it.
  Future<PrayerTimeAlarmConfig?> getPrayerTimes() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_prayerTimesKey);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final names = (json['prayers'] as List<dynamic>? ?? const [])
        .map((e) => e as String)
        .toSet();
    return PrayerTimeAlarmConfig(
      enabled: json['enabled'] as bool? ?? false,
      prayers: PrayerType.values.where((p) => names.contains(p.name)).toSet(),
      minutesBefore: json['minutesBefore'] as int? ?? 0,
    );
  }

  Future<void> savePrayerTimes(PrayerTimeAlarmConfig config) async {
    final prefs = await _prefs;
    await prefs.setString(
      _prayerTimesKey,
      jsonEncode({
        'enabled': config.enabled,
        'prayers': config.prayers.map((p) => p.name).toList()..sort(),
        'minutesBefore': config.minutesBefore,
      }),
    );
  }

  /// The Ramadan sahur alarm; null when the user never touched it.
  Future<SahurAlarmConfig?> getSahur() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_sahurKey);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final minutes = json['minutesBefore'] as int?;
    return SahurAlarmConfig(
      enabled: json['enabled'] as bool? ?? false,
      minutesBefore: kSahurLeadMinutes.contains(minutes)
          ? minutes!
          : kDefaultSahurLeadMinutes,
      mission: _missionFromJson(json),
    );
  }

  Future<void> saveSahur(SahurAlarmConfig config) async {
    final prefs = await _prefs;
    await prefs.setString(
      _sahurKey,
      jsonEncode({
        'enabled': config.enabled,
        'minutesBefore': config.minutesBefore,
        'dismissMission': config.mission.name,
      }),
    );
  }

  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(_tahajjudKey);
    await prefs.remove(_sabahKey);
    await prefs.remove(_prayerTimesKey);
    await prefs.remove(_sahurKey);
  }

  // --- mapping (kept in the data layer so the domain stays persistence-free)

  Map<String, dynamic> _toJson(AlarmConfig c) => {
        'enabled': c.enabled,
        'tahajjudPreset': c.tahajjudPreset?.name,
        'customTime': c.customTime?.toIso8601String(),
        'sabahBeforeShuruqMinutes': c.sabahBeforeShuruq?.inMinutes,
        'requiredSteps': c.requiredSteps,
        'days': c.days.toList()..sort(),
        'dismissMission': c.mission.name,
      };

  /// Missions are opt-in. Configs saved before missions existed carry a
  /// 'walkToDismiss' flag; configs saved while walking was on by default used
  /// the 'requireWalk' key, which is ignored on purpose so every alarm starts
  /// as a normal one (snooze + stop).
  static DismissMission _missionFromJson(Map<String, dynamic> json) {
    final name = json['dismissMission'] as String?;
    if (name != null) {
      return DismissMission.values
              .where((m) => m.name == name)
              .firstOrNull ??
          DismissMission.none;
    }
    return (json['walkToDismiss'] as bool? ?? false)
        ? DismissMission.walk
        : DismissMission.none;
  }

  AlarmConfig _fromJson(Map<String, dynamic> json, AlarmKind kind) {
    final presetName = json['tahajjudPreset'] as String?;
    final customRaw = json['customTime'] as String?;
    final sabahMinutes = json['sabahBeforeShuruqMinutes'] as int?;
    final daysRaw = json['days'] as List<dynamic>?;
    return AlarmConfig(
      kind: kind,
      enabled: json['enabled'] as bool? ?? true,
      tahajjudPreset: presetName == null
          ? null
          : TahajjudPreset.values.firstWhere(
              (p) => p.name == presetName,
              orElse: () => TahajjudPreset.custom,
            ),
      customTime: customRaw == null ? null : DateTime.tryParse(customRaw),
      sabahBeforeShuruq:
          sabahMinutes == null ? null : Duration(minutes: sabahMinutes),
      requiredSteps: json['requiredSteps'] as int?,
      // Older saved configs predate day-of-week selection → every day.
      days: daysRaw == null
          ? kEveryDay
          : daysRaw.map((e) => e as int).toSet(),
      mission: _missionFromJson(json),
    );
  }
}
