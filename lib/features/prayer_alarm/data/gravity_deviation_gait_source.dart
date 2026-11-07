import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../application/gait_verifier.dart';

/// Step detection from the raw accelerometer (gravity included), counting peaks
/// where the magnitude deviates from rest (~9.81 m/s²) past a threshold.
///
/// This is "method 8" from the on-device Walk test — the one that worked best
/// on real hardware. It needs NO Motion permission (raw accelerometer is
/// unrestricted on iOS, unlike CMPedometer) and is real-time. Hysteresis
/// (high/low) + a refractory period keep one footfall = one step.
class GravityDeviationGaitSource implements GaitSource {
  GravityDeviationGaitSource({Stream<AccelerometerEvent>? stream})
      : _stream = stream ??
            accelerometerEventStream(
              samplingPeriod: SensorInterval.gameInterval,
            );

  final Stream<AccelerometerEvent> _stream;

  static const double _rest = 9.81;
  static const double _high = 2.5; // deviation from rest to mark a step
  static const double _low = 1.0; // must fall below to re-arm
  static const int _refractoryMs = 300;

  @override
  Stream<void> steps() {
    late StreamController<void> controller;
    StreamSubscription<AccelerometerEvent>? sub;
    var armed = true;
    var last = DateTime.fromMillisecondsSinceEpoch(0);

    controller = StreamController<void>(
      onListen: () {
        sub = _stream.listen(
          (e) {
            final dev = (sqrt(e.x * e.x + e.y * e.y + e.z * e.z) - _rest).abs();
            if (armed && dev > _high) {
              armed = false;
              final now = DateTime.now();
              if (now.difference(last).inMilliseconds >= _refractoryMs) {
                last = now;
                if (!controller.isClosed) controller.add(null);
              }
            } else if (!armed && dev < _low) {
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
