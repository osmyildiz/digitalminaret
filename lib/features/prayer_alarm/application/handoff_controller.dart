import '../../../core/time/date_time_provider.dart';

/// What the system should do at a Fajr-handoff checkpoint (SPEC §6).
class HandoffDecision {
  const HandoffDecision({
    required this.killTahajjud,
    required this.activateSabah,
    this.tahajjudMissed = false,
  });

  /// Nothing to do — Fajr has not arrived yet.
  static const HandoffDecision none = HandoffDecision(
    killTahajjud: false,
    activateSabah: false,
  );

  /// Tear down the entire Tahajjud cycle (rings, snoozes, scheduled retries).
  final bool killTahajjud;

  /// Bring the Sabah (Fajr) alarm into control.
  final bool activateSabah;

  /// True when Fajr arrived without Tahajjud being completed — the UI then
  /// shows the localized "you missed Tahajjud" message.
  final bool tahajjudMissed;
}

/// Fajr-devir kuralı (SPEC §6).
///
/// Once Fajr arrives the whole Tahajjud cycle is closed and the Sabah alarm
/// takes over. If the user never got up for Tahajjud they are told, plainly,
/// that they missed it but are still on the hook for the morning prayer.
class HandoffController {
  HandoffController({required DateTimeProvider dateTimeProvider})
      : _clock = dateTimeProvider;

  final DateTimeProvider _clock;

  /// Evaluate the handoff at the current instant.
  ///
  /// [fajr] is the Fajr that ends this Shariah night. [tahajjudCompleted] is
  /// whether the user already got up and dismissed the Tahajjud alarm via the
  /// gait task.
  HandoffDecision evaluate({
    required DateTime fajr,
    required bool tahajjudCompleted,
  }) {
    final now = _clock.now();
    if (now.isBefore(fajr)) {
      return HandoffDecision.none;
    }
    return HandoffDecision(
      killTahajjud: true,
      activateSabah: true,
      tahajjudMissed: !tahajjudCompleted,
    );
  }
}
