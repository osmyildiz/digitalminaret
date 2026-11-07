import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../application/gait_verifier.dart';

/// Real-time, shake-resistant step detection from the accelerometer
/// (sensors_plus). Replaces the OS pedometer here because iOS `CMPedometer`
/// updates with multi-second batching latency (count sits at 0 then jumps) and
/// the accelerometer needs NO Motion permission.
///
/// The hard part is rejecting hand-shaking. A bare magnitude-threshold counter
/// counts every jolt. The fix (per the pedometer literature — Analog Devices /
/// WPI CS528): a peak only counts if it's part of a *sustained rhythmic
/// cadence*. Walking is periodic at ~1.5–2.5 Hz; a shake is irregular and
/// can't hold a steady ~0.5 s interval for several peaks in a row. So:
///   1. Detect peaks on the gravity-removed magnitude with hysteresis.
///   2. Gate inter-peak intervals to the human range [250 ms, 2000 ms].
///   3. Require [_warmup] consecutive peaks whose intervals stay within
///      [_tolerance] of the running mean before counting (then credit them);
///      any out-of-range or inconsistent interval resets the rhythm.
/// A single shake (or a few erratic jolts) never establishes the rhythm, so it
/// doesn't count; real walking confirms within ~4 steps then counts live.
class AccelerometerGaitSource implements GaitSource {
  AccelerometerGaitSource({Stream<UserAccelerometerEvent>? stream})
      : _stream = stream ??
            userAccelerometerEventStream(
              samplingPeriod: SensorInterval.gameInterval,
            );

  final Stream<UserAccelerometerEvent> _stream;

  static const double _high = 1.6; // m/s² rising-edge to mark a peak
  static const double _low = 0.7; // must fall below to re-arm
  static const int _minMs = 250; // faster than this = vibration/shake
  static const int _maxMs = 2000; // slower than this = cadence broken
  static const int _warmup = 4; // consecutive rhythmic peaks to confirm
  static const double _tolerance = 0.35; // ±35% interval consistency

  @override
  Stream<void> steps() {
    late StreamController<void> controller;
    StreamSubscription<UserAccelerometerEvent>? sub;

    var armed = true;
    DateTime? lastPeak;
    double? meanInterval;
    var rhythm = 0;
    var confirmed = false;

    void emit(int n) {
      for (var i = 0; i < n; i++) {
        if (!controller.isClosed) controller.add(null);
      }
    }

    void onPeak(DateTime t) {
      final last = lastPeak;
      if (last == null) {
        lastPeak = t;
        rhythm = 1;
        return;
      }
      final interval = t.difference(last).inMilliseconds;
      if (interval < _minMs) return; // refractory — ignore, keep lastPeak

      lastPeak = t;
      if (interval > _maxMs) {
        // Too slow → cadence broken, start a fresh sequence.
        meanInterval = null;
        rhythm = 1;
        confirmed = false;
        return;
      }
      if (meanInterval == null) {
        // Second peak of a sequence — establishes the candidate cadence.
        meanInterval = interval.toDouble();
        rhythm = 2;
        return;
      }
      final dev = (interval - meanInterval!).abs() / meanInterval!;
      if (dev <= _tolerance) {
        meanInterval = meanInterval! * 0.6 + interval * 0.4;
        rhythm++;
        if (!confirmed && rhythm >= _warmup) {
          confirmed = true;
          emit(_warmup); // credit the warm-up peaks
        } else if (confirmed) {
          emit(1);
        }
      } else {
        // Irregular interval → rhythm broken; this peak starts a new sequence.
        meanInterval = null;
        rhythm = 1;
        confirmed = false;
      }
    }

    controller = StreamController<void>(
      onListen: () {
        sub = _stream.listen(
          (e) {
            final mag = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
            if (armed && mag > _high) {
              armed = false;
              onPeak(e.timestamp);
            } else if (!armed && mag < _low) {
              armed = true;
            }
          },
          onError: (Object error, StackTrace stack) {
            if (!controller.isClosed) controller.addError(error, stack);
          },
          onDone: () {
            if (!controller.isClosed) controller.close();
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
  Future<bool> isAvailable() async =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
}
