import 'package:digitalminaret/features/prayer_alarm/domain/sink_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sinkMatchLimit', () {
    test('no pairs gives the lower bound', () {
      expect(sinkMatchLimit(const []), kVisionScale.min);
    });

    test('close references are clamped up to the lower bound', () {
      expect(sinkMatchLimit(const [0.1, 0.2, 0.15]), kVisionScale.min);
    });

    test('widest pair plus the margin inside the bounds', () {
      expect(sinkMatchLimit(const [0.2, 0.4, 0.3]), closeTo(0.55, 1e-9));
    });

    test('far-apart references are clamped down to the upper bound', () {
      expect(sinkMatchLimit(const [0.3, 0.9]), kVisionScale.max);
    });

    test('the Android scale has its own bounds and margin', () {
      expect(sinkMatchLimit(const [], kEmbedderScale), kEmbedderScale.min);
      expect(
        sinkMatchLimit(const [0.1, 0.25], kEmbedderScale),
        closeTo(0.37, 1e-9),
      );
      expect(sinkMatchLimit(const [0.5], kEmbedderScale), kEmbedderScale.max);
    });

    test('the Android upper bound stays under the closest other scene', () {
      // Measured minimum distance between unrelated scenes (2026-11-09).
      expect(kEmbedderScale.max, lessThan(0.46));
    });

    test('the iOS upper bound stays under the closest other scene', () {
      // Measured minimum distance between unrelated scenes (2026-11-07).
      expect(kVisionScale.max, lessThan(0.61));
    });
  });

  group('isSinkMatch', () {
    test('empty distances never match', () {
      expect(isSinkMatch(const [], 0.6), isFalse);
    });

    test('one close reference is enough', () {
      expect(isSinkMatch(const [0.9, 0.42, 1.1], 0.45), isTrue);
    });

    test('the limit itself matches', () {
      expect(isSinkMatch(const [0.45], 0.45), isTrue);
    });

    test('all references too far is no match', () {
      expect(isSinkMatch(const [0.7, 0.8, 0.95], 0.6), isFalse);
    });
  });

  group('WaterTracker', () {
    final t0 = DateTime(2026, 11, 7, 4, 30);
    DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

    test('the first report only starts the clock', () {
      final w = WaterTracker();
      expect(w.add(0.9, at(0)), isFalse);
      expect(w.heard, Duration.zero);
    });

    test('steady water stops the alarm after 3 s', () {
      final w = WaterTracker();
      var done = false;
      var ms = 0;
      while (!done && ms < 10000) {
        done = w.add(0.8, at(ms));
        ms += 750;
      }
      expect(done, isTrue);
      expect(w.heard, greaterThanOrEqualTo(kWaterNeeded));
      // 0 → start, then 4 × 750 ms = 3 s.
      expect(ms - 750, 3000);
      expect(w.progress, 1);
    });

    test('a long gap counts as one second at most', () {
      final w = WaterTracker();
      w.add(0.9, at(0));
      w.add(0.9, at(5000));
      expect(w.heard, const Duration(seconds: 1));
    });

    test('quiet reports add nothing and do not reset', () {
      final w = WaterTracker();
      w.add(0.9, at(0));
      w.add(0.9, at(750));
      w.add(0.1, at(1500));
      w.add(0.2, at(2250));
      expect(w.heard, const Duration(milliseconds: 750));
      w.add(0.9, at(3000));
      expect(w.heard, const Duration(milliseconds: 1500));
    });

    test('the confidence threshold is inclusive', () {
      final w = WaterTracker();
      w.add(kWaterConfidence, at(0));
      w.add(kWaterConfidence, at(500));
      expect(w.heard, const Duration(milliseconds: 500));
      w.add(kWaterConfidence - 0.01, at(1000));
      expect(w.heard, const Duration(milliseconds: 500));
    });

    test('a report out of order adds nothing', () {
      final w = WaterTracker();
      w.add(0.9, at(1000));
      w.add(0.9, at(500));
      expect(w.heard, Duration.zero);
    });

    test('stays done once done', () {
      final w = WaterTracker();
      for (var ms = 0; ms <= 4000; ms += 1000) {
        w.add(0.9, at(ms));
      }
      expect(w.isDone, isTrue);
      expect(w.add(0.0, at(5000)), isTrue);
    });
  });

  group('waterTriesBeforeDismiss', () {
    test('a recognized sink offers stop after one dry round', () {
      expect(waterTriesBeforeDismiss(recognized: true), 1);
    });

    test('an unrecognized photo still needs three dry rounds', () {
      expect(waterTriesBeforeDismiss(recognized: false), 3);
    });
  });
}
