import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'earth_globe.dart';

class DhikrGlobeTestPage extends StatefulWidget {
  const DhikrGlobeTestPage({super.key});

  @override
  State<DhikrGlobeTestPage> createState() => _DhikrGlobeTestPageState();
}

class _DhikrGlobeTestPageState extends State<DhikrGlobeTestPage>
    with SingleTickerProviderStateMixin {
  static const _target = 100;
  static const _dhikr = 'Sübhanallah';
  static const _autoStepMs = 90;

  int _count = 0;
  Timer? _autoRun;
  late final AnimationController _glow;

  @override
  void initState() {
    super.initState();
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _autoRun?.cancel();
    _glow.dispose();
    super.dispose();
  }

  // 100 tespih = tam tur (2π radyan)
  double get _rotation => (_count / _target) * 2 * math.pi;

  void _increment() {
    if (_count >= _target) return;
    setState(() => _count++);
    if (_count % 33 == 0 || _count == _target) {
      HapticFeedback.selectionClick();
    }
    if (_count == _target) _glow.forward(from: 0);
  }

  void _runTest() {
    if (_autoRun != null) return;
    _reset();
    _autoRun =
        Timer.periodic(const Duration(milliseconds: _autoStepMs), (t) {
      if (_count >= _target) {
        t.cancel();
        setState(() => _autoRun = null);
        return;
      }
      _increment();
    });
    setState(() {});
  }

  void _reset() {
    _autoRun?.cancel();
    _autoRun = null;
    _glow.reset();
    setState(() => _count = 0);
  }

  @override
  Widget build(BuildContext context) {
    final running = _autoRun != null;
    final done = _count >= _target;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1A33),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1A33),
        foregroundColor: const Color(0xFFD9B36B),
        title: const Text('Globe test'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                _dhikr,
                style: TextStyle(
                  color: Color(0xFFD9B36B),
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: running ? null : _increment,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _glow,
                        builder: (_, __) => TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: _rotation),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                          builder: (_, rot, ___) => EarthGlobe(
                            size: 240,
                            rotation: rot,
                            glow: math.sin(_glow.value * math.pi),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 64,
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(blurRadius: 12, color: Colors.black87),
                              ],
                            ),
                          ),
                          Text(
                            '/ $_target',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (done)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Completed',
                  style: TextStyle(color: Color(0xFFD9B36B), fontSize: 18),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton(
                    onPressed: running ? null : _runTest,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD9B36B),
                      side: const BorderSide(color: Color(0xFFD9B36B)),
                    ),
                    child: const Text('Test (100x)'),
                  ),
                  OutlinedButton(
                    onPressed: _reset,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD9B36B),
                      side: const BorderSide(color: Color(0xFFD9B36B)),
                    ),
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
