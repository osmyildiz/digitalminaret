import '../../../core/time/date_time_provider.dart';
import '../domain/alarm_config.dart';

/// Why a snooze request was answered the way it was.
enum SnoozeResult {
  /// Snooze granted; see [SnoozeOutcome.interval] / [nextFireTime].
  granted,

  /// Too close to the deadline (inside LOCKDOWN) — the user must get up.
  denied,

  /// A Tahajjud alarm whose night has ended (Fajr arrived). The cycle is
  /// killed and handed off to the Sabah alarm — see HandoffController.
  handoff,
}

/// The intensity the ring screen should present at a given moment.
enum EscalationLevel {
  /// Normal ringing; snooze available.
  normal,

  /// Inside LOCKDOWN — snooze refused, but the user is up or there's no
  /// emergency yet.
  lockdown,

  /// Inside ALERT and the user is not standing — fire the loud, hard-to-miss
  /// "acil alert".
  emergency,

  /// Tahajjud night has ended; the ring should close (handoff to Sabah).
  ended,
}

/// Result of a snooze request.
class SnoozeOutcome {
  const SnoozeOutcome(this.result, {this.interval, this.nextFireTime});

  final SnoozeResult result;

  /// The granted snooze length (null unless [result] is
  /// [SnoozeResult.granted]).
  final Duration? interval;

  /// When the alarm should fire again (null unless granted).
  final DateTime? nextFireTime;
}

/// Adaptive snooze + escalation engine (SPEC §4).
///
/// Pure decision logic over an injected clock. It does not schedule anything
/// or read sensors; it only decides *what should happen now* given the
/// deadline, how many times the user has snoozed, and whether they're
/// currently standing/walking.
///
/// Deadlines per alarm kind:
///   - Tahajjud → Fajr_next (after which the cycle is killed, §6)
///   - Sabah    → Shuruq
class SnoozeEngine {
  SnoozeEngine({
    required DateTimeProvider dateTimeProvider,
    this.lockdown = kLockdown,
    this.alert = kAlert,
    this.maxFreeSnoozes = kMaxFreeSnoozes,
    this.freeSnoozeInterval = kFreeSnoozeInterval,
    this.aggressiveInterval = kAggressiveInterval,
  })  : _clock = dateTimeProvider,
        assert(alert <= lockdown, 'ALERT must sit inside LOCKDOWN');

  /// No snooze is allowed once this little time remains before the deadline.
  static const Duration kLockdown = Duration(minutes: 10);

  /// Inside this margin (and not standing) we escalate to the acil alert.
  static const Duration kAlert = Duration(minutes: 5);

  /// After this many snoozes, intervals drop to [kAggressiveInterval].
  static const int kMaxFreeSnoozes = 3;

  /// Snooze length while snoozeCount < [kMaxFreeSnoozes].
  static const Duration kFreeSnoozeInterval = Duration(minutes: 5);

  /// Snooze length once the user has hit [kMaxFreeSnoozes].
  static const Duration kAggressiveInterval = Duration(minutes: 1);

  final DateTimeProvider _clock;
  final Duration lockdown;
  final Duration alert;
  final int maxFreeSnoozes;
  final Duration freeSnoozeInterval;
  final Duration aggressiveInterval;

  /// Decide what happens when the user presses snooze.
  ///
  /// [deadline] is Fajr for a Tahajjud alarm, Shuruq for a Sabah alarm.
  /// [snoozeCount] is how many times the user has already snoozed *this*
  /// ring.
  SnoozeOutcome requestSnooze({
    required AlarmKind kind,
    required DateTime deadline,
    required int snoozeCount,
  }) {
    final now = _clock.now();

    // §6: a Tahajjud alarm whose Fajr has arrived is over — hand off.
    if (kind == AlarmKind.tahajjud && !now.isBefore(deadline)) {
      return const SnoozeOutcome(SnoozeResult.handoff);
    }

    final remaining = deadline.difference(now);

    // §4: inside LOCKDOWN, snoozing is refused outright.
    if (remaining <= lockdown) {
      return const SnoozeOutcome(SnoozeResult.denied);
    }

    final Duration interval;
    if (snoozeCount < maxFreeSnoozes) {
      // min(freeSnoozeInterval, remaining - LOCKDOWN): never snooze into the
      // lockdown zone.
      final headroom = remaining - lockdown;
      interval =
          headroom < freeSnoozeInterval ? headroom : freeSnoozeInterval;
    } else {
      interval = aggressiveInterval;
    }

    return SnoozeOutcome(
      SnoozeResult.granted,
      interval: interval,
      nextFireTime: now.add(interval),
    );
  }

  /// The intensity the ring should present *right now*, independent of any
  /// user action. Used to decide when to fire the acil alert and when to
  /// close a Tahajjud ring at Fajr.
  EscalationLevel currentLevel({
    required AlarmKind kind,
    required DateTime deadline,
    required bool userStanding,
  }) {
    final now = _clock.now();

    if (kind == AlarmKind.tahajjud && !now.isBefore(deadline)) {
      return EscalationLevel.ended;
    }

    final remaining = deadline.difference(now);

    // Emergency takes priority: out of time and still in bed.
    if (remaining <= alert && !userStanding) {
      return EscalationLevel.emergency;
    }
    if (remaining <= lockdown) {
      return EscalationLevel.lockdown;
    }
    return EscalationLevel.normal;
  }
}
