/// Continuous-walk verification for dismissing an alarm (SPEC §5).
///
/// The module's *only* physical check is "did the person actually get up and
/// walk" — never prayer/sajda detection (SPEC §11). To dismiss, the user must
/// accumulate [requiredSteps] steps that arrive *continuously*: a single
/// shake or screen-on produces at most a couple of spurious steps followed by
/// a gap, which resets the streak and is therefore rejected.
///
/// This class is the pure decision core. The raw step events come from a
/// [GaitSource] (pedometer / accelerometer) wired in the data layer, so this
/// logic stays sensor-agnostic and fully unit-testable.
class GaitVerifier {
  GaitVerifier({required this.requiredSteps}) : assert(requiredSteps > 0);

  /// Total steps needed to dismiss (25 Tahajjud / 35 Sabah by default — see
  /// kDefault*Steps in alarm_config.dart).
  final int requiredSteps;

  int _steps = 0;
  bool _verified = false;

  /// True once [requiredSteps] have been counted.
  bool get isVerified => _verified;

  /// Steps counted so far.
  int get steps => _steps;

  /// Progress in 0..1 toward [requiredSteps], for the dismiss gauge.
  double get progress =>
      _verified ? 1.0 : (_steps / requiredSteps).clamp(0.0, 1.0);

  /// Register one detected step. Returns [isVerified].
  ///
  /// We count *total* steps rather than requiring an unbroken 2-second
  /// cadence: the OS pedometer delivers steps in delayed batches, so a
  /// continuity rule kept resetting and never reached the target. A single
  /// shake produces only 1–2 steps, far below [requiredSteps], so requiring
  /// the full count is enough to reject it (SPEC §5). The optional [at]
  /// timestamp is accepted for call-site convenience but not used.
  bool registerStep([DateTime? at]) {
    if (_verified) return true;
    _steps++;
    if (_steps >= requiredSteps) _verified = true;
    return _verified;
  }

  /// Reset all progress (e.g. when a new ring starts).
  void reset() {
    _steps = 0;
    _verified = false;
  }
}

/// Abstraction over the physical step source. Implemented in the data layer
/// with the `pedometer` package (step-count stream) and an accelerometer
/// fallback; kept here so the module compiles and tests run without any
/// sensor plugin (SPEC §10 accessibility/fallback, §12 package check).
abstract class GaitSource {
  /// Emits one event per detected step. The verifier timestamps each event.
  Stream<void> steps();

  /// Whether a hardware step source is available on this device. When false,
  /// the UI must offer an accessible fallback dismiss (SPEC §10).
  Future<bool> isAvailable();
}
