import '../../../core/enums/prayer_type.dart';

/// The five daily prayers an optional prayer-time alarm can follow (Sunrise
/// is a time marker, not a prayer, so it is not offered).
const List<PrayerType> kAlarmablePrayers = [
  PrayerType.fajr,
  PrayerType.dhuhr,
  PrayerType.asr,
  PrayerType.maghrib,
  PrayerType.isha,
];

/// Offsets the user can pick: ring at the prayer time or a few minutes before.
const List<int> kPrayerAlarmLeadMinutes = [0, 5, 10, 15];

/// Optional alarm at the regular prayer times (opt-in, off by default).
/// Unlike the Tahajjud/Sabah alarms it has no walking task — a plain alarm
/// the user stops or snoozes.
class PrayerTimeAlarmConfig {
  const PrayerTimeAlarmConfig({
    this.enabled = false,
    this.prayers = const {},
    this.minutesBefore = 0,
  });

  final bool enabled;
  final Set<PrayerType> prayers;
  final int minutesBefore;

  bool get isActive => enabled && prayers.isNotEmpty;

  PrayerTimeAlarmConfig copyWith({
    bool? enabled,
    Set<PrayerType>? prayers,
    int? minutesBefore,
  }) =>
      PrayerTimeAlarmConfig(
        enabled: enabled ?? this.enabled,
        prayers: prayers ?? this.prayers,
        minutesBefore: minutesBefore ?? this.minutesBefore,
      );
}
