import 'package:digitalminaret/features/prayer_alarm/application/gait_verifier.dart';
import 'package:digitalminaret/features/prayer_alarm/application/handoff_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_support/fakes/fake_date_time_provider.dart';

void main() {
  group('HandoffController (§6)', () {
    final fajr = DateTime(2026, 1, 11, 6, 0);

    test('no-op before Fajr', () {
      final clock = FakeDateTimeProvider(DateTime(2026, 1, 11, 4, 0));
      final c = HandoffController(dateTimeProvider: clock);
      final d = c.evaluate(fajr: fajr, tahajjudCompleted: false);
      expect(d.killTahajjud, isFalse);
      expect(d.activateSabah, isFalse);
      expect(d.tahajjudMissed, isFalse);
    });

    test('at Fajr without completion: kill, activate, missed flag', () {
      final clock = FakeDateTimeProvider(fajr);
      final c = HandoffController(dateTimeProvider: clock);
      final d = c.evaluate(fajr: fajr, tahajjudCompleted: false);
      expect(d.killTahajjud, isTrue);
      expect(d.activateSabah, isTrue);
      expect(d.tahajjudMissed, isTrue);
    });

    test('at Fajr after completion: hand off silently', () {
      final clock = FakeDateTimeProvider(DateTime(2026, 1, 11, 6, 1));
      final c = HandoffController(dateTimeProvider: clock);
      final d = c.evaluate(fajr: fajr, tahajjudCompleted: true);
      expect(d.killTahajjud, isTrue);
      expect(d.activateSabah, isTrue);
      expect(d.tahajjudMissed, isFalse);
    });
  });

  group('GaitVerifier (§5)', () {
    test('reaches verification after requiredSteps total', () {
      final v = GaitVerifier(requiredSteps: 5);
      for (var i = 0; i < 4; i++) {
        expect(v.registerStep(), isFalse);
      }
      expect(v.registerStep(), isTrue);
      expect(v.isVerified, isTrue);
      expect(v.progress, 1.0);
    });

    test('a single shake (one or two steps) never verifies', () {
      final v = GaitVerifier(requiredSteps: 25);
      v.registerStep();
      v.registerStep();
      expect(v.steps, 2);
      expect(v.isVerified, isFalse);
    });

    test('steps accumulate across batched/delayed delivery (no reset)', () {
      // The OS pedometer delivers in delayed bursts; total must keep growing.
      final v = GaitVerifier(requiredSteps: 6);
      v.registerStep(); // burst 1
      v.registerStep();
      expect(v.steps, 2);
      // ...long pause, then another burst — must NOT reset.
      v.registerStep(); // burst 2
      v.registerStep();
      v.registerStep();
      v.registerStep();
      expect(v.steps, 6);
      expect(v.isVerified, isTrue);
    });

    test('progress reflects partial count', () {
      final v = GaitVerifier(requiredSteps: 10);
      for (var i = 0; i < 5; i++) {
        v.registerStep();
      }
      expect(v.progress, 0.5);
    });

    test('reset clears progress', () {
      final v = GaitVerifier(requiredSteps: 3);
      for (var i = 0; i < 3; i++) {
        v.registerStep();
      }
      expect(v.isVerified, isTrue);
      v.reset();
      expect(v.isVerified, isFalse);
      expect(v.steps, 0);
    });
  });
}
