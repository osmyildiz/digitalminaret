import '../../core/enums/calculation_method.dart';
import '../../core/enums/high_latitude_rule.dart';
import '../../core/enums/madhab.dart';
import '../../core/enums/time_format.dart';
import '../../core/enums/home_layout.dart';
import '../../core/enums/prayer_alert_mode.dart';
import '../../core/enums/prayer_type.dart';
import '../../core/constants/adhan_packs.dart';

class SettingsModel {
  const SettingsModel({
    required this.calculationMethod,
    required this.madhab,
    this.highLatitudeRule = HighLatitudeRule.auto,
    this.timeFormat = TimeFormat.system,
    this.homeLayout = HomeLayout.nextFocus,
    this.prayerAdjustments = const {},
    required this.selectedAdhanPackId,
    required this.notificationsEnabled,
    required this.adhanSoundEnabled,
    required this.postAdhanDuaEnabled,
    required this.enabledPrayers,
    required this.prayerAlertModes,
    this.locale = 'en',
    this.liveActivityEnabled = true,
  });

  final CalculationMethod calculationMethod;
  final Madhab madhab;
  /// High-latitude Fajr/Isha estimation. [HighLatitudeRule.auto] picks the
  /// right rule per method (Diyanet → nearest-day freeze, else angle-based).
  final HighLatitudeRule highLatitudeRule;
  /// 12h / 24h clock display. [TimeFormat.system] follows the device setting.
  final TimeFormat timeFormat;
  /// Home screen arrangement (see [HomeLayout]).
  final HomeLayout homeLayout;
  /// Manual per-prayer fine-tune in minutes (e.g. to match a local mosque).
  /// Missing entries mean 0. Range is clamped to ±30 in the UI.
  final Map<PrayerType, int> prayerAdjustments;
  final String selectedAdhanPackId;

  /// Stable signature of the non-zero adjustments, used for cache invalidation.
  String get adjustmentsKey {
    final entries =
        prayerAdjustments.entries.where((e) => e.value != 0).toList()
          ..sort((a, b) => a.key.name.compareTo(b.key.name));
    return entries.map((e) => '${e.key.name}:${e.value}').join(',');
  }
  final bool notificationsEnabled;
  final bool adhanSoundEnabled;
  final bool postAdhanDuaEnabled;
  final Map<PrayerType, bool> enabledPrayers;
  final Map<PrayerType, PrayerAlertMode> prayerAlertModes;
  final String locale;
  /// Lock-screen / Dynamic Island live timeline (iOS Live Activity,
  /// Android ongoing notification). User-toggleable.
  final bool liveActivityEnabled;

  factory SettingsModel.defaults() {
    return const SettingsModel(
      calculationMethod: CalculationMethod.isna,
      madhab: Madhab.nonHanafi,
      highLatitudeRule: HighLatitudeRule.auto,
      timeFormat: TimeFormat.system,
      selectedAdhanPackId: AdhanPacks.defaultPackId,
      // Off until the user opts in (which triggers the OS permission prompt),
      // so notifications never appear "on" while silently not firing.
      notificationsEnabled: false,
      adhanSoundEnabled: true,
      postAdhanDuaEnabled: true,
      enabledPrayers: {
        PrayerType.fajr: true,
        PrayerType.sunrise: false,
        PrayerType.dhuhr: true,
        PrayerType.asr: true,
        PrayerType.maghrib: true,
        PrayerType.isha: true,
      },
      prayerAlertModes: {
        PrayerType.fajr: PrayerAlertMode.sound,
        PrayerType.sunrise: PrayerAlertMode.off,
        PrayerType.dhuhr: PrayerAlertMode.sound,
        PrayerType.asr: PrayerAlertMode.sound,
        PrayerType.maghrib: PrayerAlertMode.sound,
        PrayerType.isha: PrayerAlertMode.sound,
      },
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calculationMethod': calculationMethod.name,
      'madhab': madhab.name,
      'highLatitudeRule': highLatitudeRule.name,
      'timeFormat': timeFormat.name,
      'homeLayout': homeLayout.name,
      'prayerAdjustments': prayerAdjustments.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'selectedAdhanPackId': selectedAdhanPackId,
      'notificationsEnabled': notificationsEnabled,
      'adhanSoundEnabled': adhanSoundEnabled,
      'postAdhanDuaEnabled': postAdhanDuaEnabled,
      'enabledPrayers': enabledPrayers.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'prayerAlertModes': prayerAlertModes.map(
        (key, value) => MapEntry(key.name, value.name),
      ),
      'locale': locale,
      'liveActivityEnabled': liveActivityEnabled,
    };
  }

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    final enabledPrayersJson =
        json['enabledPrayers'] as Map<String, dynamic>? ?? {};
    final prayerAlertModesJson =
        json['prayerAlertModes'] as Map<String, dynamic>? ?? {};

    return SettingsModel(
      calculationMethod: CalculationMethod.values.firstWhere(
        (e) => e.name == json['calculationMethod'],
        orElse: () => CalculationMethod.isna,
      ),
      madhab: Madhab.values.firstWhere(
        (e) => e.name == json['madhab'],
        orElse: () => Madhab.nonHanafi,
      ),
      highLatitudeRule: HighLatitudeRule.values.firstWhere(
        (e) => e.name == json['highLatitudeRule'],
        orElse: () => HighLatitudeRule.auto,
      ),
      timeFormat: TimeFormat.values.firstWhere(
        (e) => e.name == json['timeFormat'],
        orElse: () => TimeFormat.system,
      ),
      homeLayout: HomeLayout.values.firstWhere(
        (e) => e.name == json['homeLayout'],
        orElse: () => HomeLayout.nextFocus,
      ),
      prayerAdjustments: {
        for (final p in PrayerType.values)
          if ((((json['prayerAdjustments']
                          as Map<String, dynamic>?)?[p.name] as num?)
                      ?.toInt() ??
                  0) !=
              0)
            p: ((json['prayerAdjustments'] as Map<String, dynamic>)[p.name]
                    as num)
                .toInt(),
      },
      selectedAdhanPackId:
          json['selectedAdhanPackId'] as String? ?? AdhanPacks.defaultPackId,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      adhanSoundEnabled: json['adhanSoundEnabled'] as bool? ?? true,
      postAdhanDuaEnabled: json['postAdhanDuaEnabled'] as bool? ?? true,
      enabledPrayers: {
        for (final prayer in PrayerType.values)
          prayer: enabledPrayersJson[prayer.name] as bool? ?? true,
      },
      prayerAlertModes: {
        for (final prayer in PrayerType.values)
          prayer: _parsePrayerAlertMode(
            rawValue: prayerAlertModesJson[prayer.name],
            fallbackEnabled: enabledPrayersJson[prayer.name] as bool? ?? true,
          ),
      },
      locale: json['locale'] as String? ?? 'en',
      liveActivityEnabled: json['liveActivityEnabled'] as bool? ?? true,
    );
  }

  SettingsModel copyWith({
    CalculationMethod? calculationMethod,
    Madhab? madhab,
    HighLatitudeRule? highLatitudeRule,
    TimeFormat? timeFormat,
    HomeLayout? homeLayout,
    Map<PrayerType, int>? prayerAdjustments,
    String? selectedAdhanPackId,
    bool? notificationsEnabled,
    bool? adhanSoundEnabled,
    bool? postAdhanDuaEnabled,
    Map<PrayerType, bool>? enabledPrayers,
    Map<PrayerType, PrayerAlertMode>? prayerAlertModes,
    String? locale,
    bool? liveActivityEnabled,
  }) {
    return SettingsModel(
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhab: madhab ?? this.madhab,
      highLatitudeRule: highLatitudeRule ?? this.highLatitudeRule,
      timeFormat: timeFormat ?? this.timeFormat,
      homeLayout: homeLayout ?? this.homeLayout,
      prayerAdjustments: prayerAdjustments ?? this.prayerAdjustments,
      selectedAdhanPackId: selectedAdhanPackId ?? this.selectedAdhanPackId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      adhanSoundEnabled: adhanSoundEnabled ?? this.adhanSoundEnabled,
      postAdhanDuaEnabled: postAdhanDuaEnabled ?? this.postAdhanDuaEnabled,
      enabledPrayers: enabledPrayers ?? this.enabledPrayers,
      prayerAlertModes: prayerAlertModes ?? this.prayerAlertModes,
      locale: locale ?? this.locale,
      liveActivityEnabled: liveActivityEnabled ?? this.liveActivityEnabled,
    );
  }

  static PrayerAlertMode _parsePrayerAlertMode({
    required dynamic rawValue,
    required bool fallbackEnabled,
  }) {
    if (rawValue is String) {
      return PrayerAlertMode.values.firstWhere(
        (mode) => mode.name == rawValue,
        orElse: () =>
            fallbackEnabled ? PrayerAlertMode.sound : PrayerAlertMode.off,
      );
    }
    return fallbackEnabled ? PrayerAlertMode.sound : PrayerAlertMode.off;
  }
}
