import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/accelerometer_gait_source.dart';
import '../data/pedometer_gait_source.dart';
import 'alarm_theme.dart';

/// Diagnostic harness: try several step-detection methods one by one on the
/// real device and see which counts real walking to the target WITHOUT
/// counting hand-shaking. Reached from the bottom of the alarm setup screen.
/// Deliberately not localized — it's a tuning/diagnostic tool.
class WalkTestScreen extends StatelessWidget {
  const WalkTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AlarmScaffold(
      title: 'Walk (test)',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            'Bir yöntem aç, yürü ve 25 adımı sayıyor mu bak. Saymıyorsa / '
            'sallamayı sayıyorsa geri dön, sıradakini dene. Hangisi çalışırsa '
            'onu söyle, alarmı ona sabitleriz.',
            style: GoogleFonts.manrope(
              color: kAlarmTextDim,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < kWalkMethods.length; i++) ...[
            _MethodCard(index: i + 1, method: kWalkMethods[i]),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class WalkMethod {
  const WalkMethod(this.name, this.desc, this.build, {this.raw = false});

  final String name;
  final String desc;

  /// Returns a stream of the running step count for this method.
  final Stream<int> Function() build;

  /// True when the stream emits a raw cumulative value (just watch it move),
  /// not a from-zero count.
  final bool raw;
}

// --- detector helpers ------------------------------------------------------

double _mag(num x, num y, num z) => sqrt(x * x + y * y + z * z);

/// Generic hysteresis + refractory peak counter over a scalar signal.
Stream<int> _peaks(
  Stream<double> signal, {
  required double high,
  required double low,
  int refractoryMs = 280,
}) {
  late StreamController<int> c;
  StreamSubscription<double>? sub;
  var count = 0;
  var armed = true;
  var last = DateTime.fromMillisecondsSinceEpoch(0);
  c = StreamController<int>(
    onListen: () {
      sub = signal.listen((v) {
        if (armed && v > high) {
          armed = false;
          final now = DateTime.now();
          if (now.difference(last).inMilliseconds >= refractoryMs) {
            last = now;
            count++;
            if (!c.isClosed) c.add(count);
          }
        } else if (!armed && v < low) {
          armed = true;
        }
      }, cancelOnError: false);
    },
    onCancel: () async => sub?.cancel(),
  );
  return c.stream;
}

Stream<double> _userMag() =>
    userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .map((e) => _mag(e.x, e.y, e.z));

Stream<double> _userMagSmoothed() {
  var s = 0.0;
  return _userMag().map((m) {
    s = s * 0.7 + m * 0.3;
    return s;
  });
}

Stream<double> _accelGravityDeviation() =>
    accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .map((e) => (_mag(e.x, e.y, e.z) - 9.81).abs());

Stream<double> _userZ() =>
    userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .map((e) => e.z.abs());

Stream<double> _gyroMag() =>
    gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval)
        .map((e) => _mag(e.x, e.y, e.z));

/// Analog Devices style dynamic threshold: count downward crossings of the
/// running (max+min)/2 over a sliding window.
Stream<int> _dynamicThreshold() {
  late StreamController<int> c;
  StreamSubscription<double>? sub;
  var count = 0;
  double? prev;
  var mx = -1e9, mn = 1e9, n = 0;
  var armed = true;
  var last = DateTime.fromMillisecondsSinceEpoch(0);
  c = StreamController<int>(
    onListen: () {
      sub = _userMag().listen((v) {
        mx = max(mx, v);
        mn = min(mn, v);
        if (++n >= 50) {
          n = 0;
          mx = v;
          mn = v;
        }
        final thr = (mx + mn) / 2;
        final p = prev;
        if (p != null && p >= thr && v < thr && armed) {
          final now = DateTime.now();
          if (now.difference(last).inMilliseconds >= 280) {
            last = now;
            count++;
            if (!c.isClosed) c.add(count);
          }
        }
        armed = (mx - mn) > 0.6; // require some dynamic range
        prev = v;
      }, cancelOnError: false);
    },
    onCancel: () async => sub?.cancel(),
  );
  return c.stream;
}

Stream<int> _countOf(Stream<void> steps) {
  late StreamController<int> c;
  StreamSubscription<void>? sub;
  var count = 0;
  c = StreamController<int>(
    onListen: () {
      sub = steps.listen(
        (_) {
          count++;
          if (!c.isClosed) c.add(count);
        },
        onError: (Object _) {},
        cancelOnError: false,
      );
    },
    onCancel: () async => sub?.cancel(),
  );
  return c.stream;
}

final List<WalkMethod> kWalkMethods = [
  WalkMethod('1 · Pedometre (CMPedometer)',
      'iPhone Fitness motoru. Doğru ama gecikmeli.', () => _countOf(PedometerGaitSource().steps())),
  WalkMethod('2 · İvme — eşik (çok hassas)', 'mag>1.0', () => _peaks(_userMag(), high: 1.0, low: 0.5, refractoryMs: 250)),
  WalkMethod('3 · İvme — eşik (orta)', 'mag>1.8', () => _peaks(_userMag(), high: 1.8, low: 0.8)),
  WalkMethod('4 · İvme — eşik (az hassas)', 'mag>3.0', () => _peaks(_userMag(), high: 3.0, low: 1.2, refractoryMs: 320)),
  WalkMethod('5 · İvme — kadans kapılı', 'ritim şartı (anti-sallama)', () => _countOf(AccelerometerGaitSource().steps())),
  WalkMethod('6 · İvme — dinamik eşik', 'Analog Devices (max+min)/2', _dynamicThreshold),
  WalkMethod('7 · İvme — yumuşatılmış', 'EMA + eşik', () => _peaks(_userMagSmoothed(), high: 1.2, low: 0.6)),
  WalkMethod('8 · İvme (yerçekimli) — sapma', '|mag-9.81|>2.5', () => _peaks(_accelGravityDeviation(), high: 2.5, low: 1.0, refractoryMs: 300)),
  WalkMethod('9 · İvme — Z ekseni', '|z|>1.5', () => _peaks(_userZ(), high: 1.5, low: 0.6)),
  WalkMethod('10 · Jiroskop — dönüş', 'gyro mag>1.5', () => _peaks(_gyroMag(), high: 1.5, low: 0.6)),
  WalkMethod(
    '11 · Pedometre — HAM veri',
    'CMPedometer ne gönderiyor? Yürüyünce bu sayı değişiyor mu, hiç veri '
        'geliyor mu? (boot’tan beri toplam adım)',
    () => Pedometer.stepCountStream.map((e) => e.steps),
    raw: true,
  ),
];

class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.index, required this.method});

  final int index;
  final WalkMethod method;

  @override
  Widget build(BuildContext context) {
    return AlarmGlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => _MethodView(method: method)),
        ),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.name,
                      style: GoogleFonts.manrope(
                        color: kAlarmText,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.desc,
                      style: GoogleFonts.manrope(
                        color: kAlarmTextFaint,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0x66FFD98F)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodView extends StatefulWidget {
  const _MethodView({required this.method});

  final WalkMethod method;

  @override
  State<_MethodView> createState() => _MethodViewState();
}

class _MethodViewState extends State<_MethodView> {
  static const int target = 25;
  StreamSubscription<int>? _sub;
  int _value = 0;

  @override
  void initState() {
    super.initState();
    _requestMotion();
    _start();
  }

  Future<void> _requestMotion() async {
    try {
      await Permission.activityRecognition.request();
      await Permission.sensors.request();
    } catch (_) {}
  }

  void _start() {
    _sub?.cancel();
    setState(() => _value = 0);
    _sub = widget.method.build().listen((v) {
      if (mounted) setState(() => _value = v);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = !widget.method.raw && _value >= target;
    return AlarmScaffold(
      title: widget.method.name,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.method.desc,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(color: kAlarmTextDim, fontSize: 14),
            ),
            const SizedBox(height: 30),
            Text(
              '$_value',
              style: GoogleFonts.manrope(
                color: done ? kAlarmMint : Colors.white,
                fontSize: 110,
                height: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (!widget.method.raw)
              Text(
                '/ $target',
                style: GoogleFonts.manrope(
                  color: const Color(0x99D2DAF3),
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 20),
            if (done)
              Text(
                '✓ Bu yöntem çalışıyor!',
                style: GoogleFonts.manrope(
                  color: kAlarmMint,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              )
            else
              Text(
                'Yürü — sayıyor mu? Sonra telefonu salla — sallamayı '
                'sayıyor mu?',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: kAlarmTextFaint,
                  fontSize: 13,
                ),
              ),
            const SizedBox(height: 36),
            OutlinedButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.refresh_rounded, color: kAlarmGold),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                side: BorderSide(color: kAlarmGold.withValues(alpha: 0.5)),
              ),
              label: Text(
                'Sıfırla',
                style: GoogleFonts.manrope(
                  color: kAlarmGold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
