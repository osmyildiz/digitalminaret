import 'dart:math';

import 'package:digitalminaret/features/prayer_alarm/domain/dhikr_missions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 11, 8, 4, 0);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  test('the list has ten dhikr with unique ids and backgrounds', () {
    expect(kDhikrMissions, hasLength(10));
    expect(kDhikrMissions.map((d) => d.id).toSet(), hasLength(10));
    expect(kDhikrMissions.map((d) => d.background).toSet(), hasLength(10));
    expect(
      kDhikrMissions.map((d) => d.target).toList(),
      [33, 33, 100, 100, 100, 100, 100, 100, 129, 33],
    );
  });

  test('pickDhikr never repeats the last one', () {
    final rnd = Random(1);
    for (var last = 1; last <= 10; last++) {
      for (var i = 0; i < 50; i++) {
        expect(pickDhikr(rnd, lastId: last).id, isNot(last));
      }
    }
  });

  test('counting at a steady pace reaches the target', () {
    final d = kDhikrMissions.firstWhere((d) => d.id == 10); // 33, max 6/10s
    final c = DhikrCounter(d);
    DhikrTapResult? last;
    for (var i = 0; i < d.target; i++) {
      last = c.tap(at(i * 1700)); // ~5.9 taps per 10 s
    }
    expect(last, DhikrTapResult.completed);
    expect(c.isComplete, isTrue);
  });

  test('more taps than allowed in 10 s resets to zero', () {
    final d = kDhikrMissions.firstWhere((d) => d.id == 3); // max 10/10s
    final c = DhikrCounter(d);
    for (var i = 0; i < 10; i++) {
      expect(c.tap(at(i * 500)), DhikrTapResult.counted);
    }
    expect(c.count, 10);
    expect(c.tap(at(5000)), DhikrTapResult.reset);
    expect(c.count, 0);
    // After the reset the window starts fresh.
    expect(c.tap(at(6000)), DhikrTapResult.counted);
    expect(c.count, 1);
  });

  test('taps older than 10 s fall out of the window', () {
    final d = kDhikrMissions.firstWhere((d) => d.id == 3);
    final c = DhikrCounter(d);
    for (var i = 0; i < 10; i++) {
      c.tap(at(i * 100));
    }
    // 10 taps in the first second; the 11th tap 10 s after the first one
    // only sees 10 taps in its window.
    expect(c.tap(at(10000)), DhikrTapResult.counted);
    expect(c.count, 11);
  });
}
