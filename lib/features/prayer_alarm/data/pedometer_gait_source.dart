import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';

import '../application/gait_verifier.dart';

/// Real [GaitSource] backed by the `pedometer` package (4.2.0).
///
/// The OS pedometer reports a *cumulative* step count. We diff consecutive
/// readings and emit one event per new step, which is exactly what
/// [GaitVerifier] consumes. Batched updates (the OS may deliver several steps
/// at once) arrive close together in time, so they still read as continuous
/// walking — an isolated shake produces at most one or two steps then a long
/// gap and never reaches the required streak (SPEC §5).
///
/// Permissions (handled at the call site): Android `ACTIVITY_RECOGNITION`,
/// iOS `NSMotionUsageDescription`. If no hardware step counter exists the
/// stream errors; the ring screen then surfaces an accessible manual-dismiss
/// fallback (SPEC §10).
class PedometerGaitSource implements GaitSource {
  PedometerGaitSource({Stream<StepCount>? stepCountStream})
      : _stepCountStream = stepCountStream ?? Pedometer.stepCountStream;

  final Stream<StepCount> _stepCountStream;

  @override
  Stream<void> steps() {
    int? lastCumulative;
    late StreamController<void> controller;
    StreamSubscription<StepCount>? sub;

    controller = StreamController<void>(
      onListen: () {
        sub = _stepCountStream.listen(
          (event) {
            final total = event.steps;
            final previous = lastCumulative;
            lastCumulative = total;
            if (previous == null) {
              // First reading is only a baseline — no movement implied.
              return;
            }
            final delta = total - previous;
            // Guard against counter resets (delta < 0) and absurd jumps.
            final clamped = delta < 0 ? 0 : (delta > 50 ? 50 : delta);
            for (var i = 0; i < clamped; i++) {
              if (!controller.isClosed) controller.add(null);
            }
          },
          onError: (Object error, StackTrace stack) {
            if (!controller.isClosed) controller.addError(error, stack);
          },
          cancelOnError: false,
        );
      },
      onCancel: () async {
        await sub?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  Future<bool> isAvailable() async {
    // Web has no pedometer; mobile platforms expose one when hardware allows.
    // We optimistically report availability on mobile and let a stream error
    // trigger the UI fallback, since there is no synchronous capability probe.
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }
}
