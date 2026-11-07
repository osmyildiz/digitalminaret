import 'package:digitalminaret/features/prayer_alarm/data/accelerometer_gait_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  final base = DateTime(2026, 1, 1, 0, 0, 0);

  // Build an accelerometer event stream with a "peak" at each given ms offset:
  // a low sample (re-arms the detector) followed by a high-magnitude sample.
  List<UserAccelerometerEvent> peaksAt(List<int> ms) {
    final out = <UserAccelerometerEvent>[];
    for (var i = 0; i < ms.length; i++) {
      if (i > 0) {
        out.add(UserAccelerometerEvent(
            0, 0, 0, base.add(Duration(milliseconds: ms[i] - 60))));
      }
      out.add(UserAccelerometerEvent(
          2.0, 0, 0, base.add(Duration(milliseconds: ms[i]))));
    }
    return out;
  }

  Future<int> countSteps(List<UserAccelerometerEvent> events) {
    final src = AccelerometerGaitSource(stream: Stream.fromIterable(events));
    return src.steps().length;
  }

  test('steady rhythmic walking is counted (after warm-up)', () async {
    // 8 peaks, a consistent 500ms apart → ~120 steps/min.
    final count = await countSteps(
      peaksAt([0, 500, 1000, 1500, 2000, 2500, 3000, 3500]),
    );
    expect(count, 8); // 4 credited at confirmation + 4 live
  });

  test('irregular shaking is rejected', () async {
    // In-range intervals but alternating 300/800ms — never a steady cadence.
    final count = await countSteps(
      peaksAt([0, 300, 1100, 1400, 2200, 2500, 3300]),
    );
    expect(count, 0);
  });

  test('a couple of jolts never reach the warm-up threshold', () async {
    final count = await countSteps(peaksAt([0, 520]));
    expect(count, 0);
  });

  test('walking resumes counting after a pause', () async {
    // 5 steady steps, a >2s gap, then 5 more steady steps. Each run confirms
    // and counts; nothing is lost.
    final count = await countSteps(
      peaksAt([0, 500, 1000, 1500, 2000, 5000, 5500, 6000, 6500, 7000]),
    );
    expect(count, 10);
  });
}
