import 'package:digitalminaret/core/review/review_prompt_policy.dart';
import 'package:digitalminaret/data/services/review_service.dart';
import 'package:digitalminaret/data/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final t0 = DateTime(2026, 12, 1, 9);

  bool allow({
    ReviewTrigger trigger = ReviewTrigger.alarmWake,
    DateTime? now,
    DateTime? firstSeenAt,
    int alarmWakeDays = 3,
    int openDays = 5,
    List<DateTime> pastAttempts = const [],
  }) => ReviewPromptPolicy.shouldRequest(
    trigger: trigger,
    now: now ?? t0.add(const Duration(days: 10)),
    firstSeenAt: firstSeenAt ?? t0,
    alarmWakeDays: alarmWakeDays,
    openDays: openDays,
    pastAttempts: pastAttempts,
  );

  group('ReviewPromptPolicy', () {
    test('asks after 3 alarm wake days once the first week is over', () {
      expect(allow(), isTrue);
    });

    test('never during the first 7 days', () {
      expect(allow(now: t0.add(const Duration(days: 6, hours: 23))), isFalse);
      expect(allow(now: t0.add(const Duration(days: 7))), isTrue);
    });

    test('unknown install date means no ask', () {
      expect(
        ReviewPromptPolicy.shouldRequest(
          trigger: ReviewTrigger.appOpen,
          now: t0,
          firstSeenAt: null,
          alarmWakeDays: 9,
          openDays: 9,
          pastAttempts: const [],
        ),
        isFalse,
      );
    });

    test('each trigger has its own threshold', () {
      expect(allow(alarmWakeDays: 2), isFalse);
      expect(allow(trigger: ReviewTrigger.appOpen, openDays: 4), isFalse);
      expect(
        allow(trigger: ReviewTrigger.appOpen, openDays: 5, alarmWakeDays: 0),
        isTrue,
      );
    });

    test('120 days between attempts, at most 2 per 365 days', () {
      final now = t0.add(const Duration(days: 400));
      expect(
        allow(now: now, pastAttempts: [now.subtract(const Duration(days: 119))]),
        isFalse,
      );
      expect(
        allow(now: now, pastAttempts: [now.subtract(const Duration(days: 120))]),
        isTrue,
      );
      expect(
        allow(
          now: now,
          pastAttempts: [
            now.subtract(const Duration(days: 300)),
            now.subtract(const Duration(days: 150)),
          ],
        ),
        isFalse,
      );
      expect(
        allow(
          now: now,
          pastAttempts: [
            now.subtract(const Duration(days: 370)),
            now.subtract(const Duration(days: 150)),
          ],
        ),
        isTrue,
      );
    });
  });

  group('ReviewService', () {
    late StorageService storage;
    late DateTime now;
    late int requests;

    ReviewService service() => ReviewService(
      storageService: storage,
      isAvailable: () async => true,
      requestReview: () async => requests++,
      now: () => now,
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      now = t0;
      requests = 0;
    });

    test('opens on the same day count once', () async {
      await service().recordAppOpen();
      now = now.add(const Duration(hours: 5));
      await service().recordAppOpen();
      expect(await storage.getOpenDays(), 1);
      now = now.add(const Duration(days: 1));
      await service().recordAppOpen();
      expect(await storage.getOpenDays(), 2);
    });

    test('first-seen date is kept once written', () async {
      await service().recordAppOpen();
      now = now.add(const Duration(days: 30));
      await service().recordAppOpen();
      expect(await storage.getFirstSeenAt(), t0);
    });

    test('third wake day after the first week requests once', () async {
      await service().recordAppOpen();
      for (var d = 8; d <= 10; d++) {
        now = t0.add(Duration(days: d));
        await service().recordAlarmWake();
        await service().recordAlarmWake(); // snooze-free second dismissal
      }
      expect(await storage.getAlarmWakeDays(), 3);
      expect(await service().maybeRequest(ReviewTrigger.alarmWake), isTrue);
      expect(requests, 1);
      expect(await service().maybeRequest(ReviewTrigger.alarmWake), isFalse);
      expect(requests, 1);
    });

    test('does nothing when the platform sheet is unavailable', () async {
      await service().recordAppOpen();
      for (var d = 8; d <= 12; d++) {
        now = t0.add(Duration(days: d));
        await service().recordAppOpen();
      }
      final unavailable = ReviewService(
        storageService: storage,
        isAvailable: () async => false,
        requestReview: () async => requests++,
        now: () => now,
      );
      expect(await unavailable.maybeRequest(ReviewTrigger.appOpen), isFalse);
      expect(requests, 0);
      expect(await storage.getReviewAttempts(), isEmpty);
    });
  });
}
