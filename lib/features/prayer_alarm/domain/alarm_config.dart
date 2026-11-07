import 'night_window.dart';

/// Which of the two alarms a config belongs to. The deadline that escalation
/// and the Fajr-handoff measure against differs per kind:
///   - [tahajjud] → deadline is Fajr_next
///   - [sabah]    → deadline is Shuruq
enum AlarmKind { tahajjud, sabah }

/// Tahajjud presets, expressed as fractions of the Shariah night plus a free
/// [custom] slot. See [NightWindow] for the underlying math.
///
/// [lastHalf] (midnight) is retained for resolution/back-compat but is no
/// longer offered as a preset — for most people midnight is before they sleep
/// (SPEC revision). The custom slot still reaches back to the half-night
/// boundary for advanced users.
enum TahajjudPreset { lastHalf, lastThird, lastSixth, custom }

/// Resolve a Tahajjud [preset] to a concrete instant in [window], independent
/// of which presets are *displayed*. Returns null for [TahajjudPreset.custom].
DateTime? tahajjudPresetTime(TahajjudPreset preset, NightWindow window) {
  switch (preset) {
    case TahajjudPreset.lastHalf:
      return window.lastHalfStart;
    case TahajjudPreset.lastThird:
      return window.lastThirdStart;
    case TahajjudPreset.lastSixth:
      return window.lastSixthStart;
    case TahajjudPreset.custom:
      return null;
  }
}

/// A small label shown next to a Tahajjud preset. Some presets carry no
/// badge. The actual text is resolved in the UI via AppLocalizations.
enum TahajjudBadge { mostVirtuous, none }

/// Display metadata for a Tahajjud preset — the enum identity plus its badge.
/// User-facing text (title/subtitle/badge label) is resolved per-locale in
/// the presentation layer, keyed off [preset]; the domain holds no copy.
class TahajjudPresetInfo {
  const TahajjudPresetInfo({required this.preset, required this.badge});

  final TahajjudPreset preset;
  final TahajjudBadge badge;

  /// Resolve this preset to a concrete instant inside [window]. Returns null
  /// for [TahajjudPreset.custom] (the caller supplies the time).
  DateTime? resolve(NightWindow window) => tahajjudPresetTime(preset, window);
}

/// The *displayed* Tahajjud presets, in order. `lastHalf` (midnight) and
/// `custom` are intentionally absent — midnight is too early for most
/// sleepers, and custom has no fixed time.
const List<TahajjudPresetInfo> kTahajjudPresets = [
  TahajjudPresetInfo(
    preset: TahajjudPreset.lastThird,
    badge: TahajjudBadge.mostVirtuous,
  ),
  TahajjudPresetInfo(
    preset: TahajjudPreset.lastSixth,
    badge: TahajjudBadge.none,
  ),
];

/// Sabah (Fajr) alarm presets, as minutes before Shuruq. 20 min is also the
/// hard latest boundary ([NightWindow.sabahLatest]).
const List<Duration> kSabahPresets = [
  Duration(minutes: 60),
  Duration(minutes: 45),
  Duration(minutes: 30),
  Duration(minutes: 20),
];

/// Default continuous-walk step counts required to dismiss each alarm
/// (SPEC §5). Configurable via [AlarmConfig.requiredSteps].
const int kDefaultTahajjudSteps = 25;
const int kDefaultSabahSteps = 35;

/// All weekdays (Mon=1 … Sun=7), i.e. "every day" — the default recurrence.
const Set<int> kEveryDay = {1, 2, 3, 4, 5, 6, 7};

/// A fully-resolved alarm the user has set up. Times are resolved against a
/// concrete [NightWindow] at scheduling time; this object stores the choice,
/// not the instant, so it survives across nights.
class AlarmConfig {
  const AlarmConfig({
    required this.kind,
    this.enabled = true,
    this.tahajjudPreset,
    this.customTime,
    this.sabahBeforeShuruq,
    this.requiredSteps,
    this.days = kEveryDay,
    this.requireWalk = true,
  });

  final AlarmKind kind;
  final bool enabled;

  /// Whether dismissing this alarm requires walking [effectiveRequiredSteps]
  /// continuous steps (SPEC §5). When false the ring screen offers a plain
  /// tap-to-dismiss button — for people who get up reliably and just want a
  /// normal alarm. Escalation/snooze still apply.
  final bool requireWalk;

  /// Weekdays this alarm repeats on (Mon=1 … Sun=7), keyed off the day the
  /// alarm *fires* (the morning you wake). [kEveryDay] means every day. An
  /// empty set effectively silences the alarm.
  final Set<int> days;

  /// For [AlarmKind.tahajjud]: which preset (or custom) was chosen.
  final TahajjudPreset? tahajjudPreset;

  /// For a custom Tahajjud or custom Sabah alarm: the user-picked time. It is
  /// re-clamped into the legal window each night before use.
  final DateTime? customTime;

  /// For [AlarmKind.sabah]: minutes before Shuruq (one of [kSabahPresets] or
  /// null when a [customTime] is used instead).
  final Duration? sabahBeforeShuruq;

  /// Override for the gait step count; falls back to the per-kind default.
  final int? requiredSteps;

  int get effectiveRequiredSteps =>
      requiredSteps ??
      (kind == AlarmKind.tahajjud
          ? kDefaultTahajjudSteps
          : kDefaultSabahSteps);

  /// Whether this alarm should fire on [weekday] (Mon=1 … Sun=7).
  bool firesOn(int weekday) => days.contains(weekday);

  /// True when every weekday is selected.
  bool get isEveryDay => days.length == 7;

  /// Resolve this config to a concrete fire time within [window], or null if
  /// it cannot be placed (e.g. disabled, or a night too short for the slot).
  DateTime? resolveFireTime(NightWindow window) {
    if (!enabled) return null;
    switch (kind) {
      case AlarmKind.tahajjud:
        final preset = tahajjudPreset;
        if (preset == null) return null;
        if (preset == TahajjudPreset.custom) {
          final t = customTime;
          return t == null ? null : window.clampTahajjudCustom(t);
        }
        return tahajjudPresetTime(preset, window);
      case AlarmKind.sabah:
        final before = sabahBeforeShuruq;
        if (before != null) return window.sabahPresetTime(before);
        final t = customTime;
        return t == null ? null : window.clampSabahCustom(t);
    }
  }

  AlarmConfig copyWith({
    bool? enabled,
    TahajjudPreset? tahajjudPreset,
    DateTime? customTime,
    Duration? sabahBeforeShuruq,
    int? requiredSteps,
    Set<int>? days,
    bool? requireWalk,
  }) {
    return AlarmConfig(
      kind: kind,
      enabled: enabled ?? this.enabled,
      tahajjudPreset: tahajjudPreset ?? this.tahajjudPreset,
      customTime: customTime ?? this.customTime,
      sabahBeforeShuruq: sabahBeforeShuruq ?? this.sabahBeforeShuruq,
      requiredSteps: requiredSteps ?? this.requiredSteps,
      days: days ?? this.days,
      requireWalk: requireWalk ?? this.requireWalk,
    );
  }
}
