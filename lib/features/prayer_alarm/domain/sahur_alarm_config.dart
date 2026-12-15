import 'alarm_config.dart';

/// Lead times the user can pick for the sahur alarm, as minutes before
/// imsak (the displayed Fajr time, which is when fasting begins).
const List<int> kSahurLeadMinutes = [30, 45, 60, 90];

/// Default lead: enough to eat without rushing and still pray Fajr.
const int kDefaultSahurLeadMinutes = 45;

/// Optional sahur alarm: rings every night of Ramadan (and only then), a
/// fixed time before imsak. Off by default; plain stop/snooze unless the
/// user picks a mission.
class SahurAlarmConfig {
  const SahurAlarmConfig({
    this.enabled = false,
    this.minutesBefore = kDefaultSahurLeadMinutes,
    this.mission = DismissMission.none,
  });

  final bool enabled;
  final int minutesBefore;
  final DismissMission mission;

  SahurAlarmConfig copyWith({
    bool? enabled,
    int? minutesBefore,
    DismissMission? mission,
  }) =>
      SahurAlarmConfig(
        enabled: enabled ?? this.enabled,
        minutesBefore: minutesBefore ?? this.minutesBefore,
        mission: mission ?? this.mission,
      );
}
