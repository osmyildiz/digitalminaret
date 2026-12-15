import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../core/review/review_prompt_policy.dart';
import 'storage_service.dart';

/// Records the signals [ReviewPromptPolicy] needs and, when it says so,
/// calls the platform's own review sheet. Never shows a dialog of its own.
class ReviewService {
  ReviewService({
    StorageService? storageService,
    Future<bool> Function()? isAvailable,
    Future<void> Function()? requestReview,
    DateTime Function()? now,
  }) : _storage = storageService ?? StorageService(),
       _isAvailable = isAvailable ?? InAppReview.instance.isAvailable,
       _requestReview = requestReview ?? InAppReview.instance.requestReview,
       _now = now ?? DateTime.now;

  final StorageService _storage;
  final Future<bool> Function() _isAvailable;
  final Future<void> Function() _requestReview;
  final DateTime Function() _now;

  /// Call once per launch.
  Future<void> recordAppOpen() async {
    final now = _now();
    await _storage.ensureFirstSeenAt(now);
    await _storage.recordOpenDay(now);
  }

  /// Call when an alarm is dismissed from the ring screen.
  Future<void> recordAlarmWake() => _storage.recordAlarmWakeDay(_now());

  /// Requests the platform review sheet if the policy allows it. Returns
  /// true when a request was made (the platform may still decide not to
  /// show anything).
  Future<bool> maybeRequest(ReviewTrigger trigger) async {
    try {
      final now = _now();
      final allowed = ReviewPromptPolicy.shouldRequest(
        trigger: trigger,
        now: now,
        firstSeenAt: await _storage.getFirstSeenAt(),
        alarmWakeDays: await _storage.getAlarmWakeDays(),
        openDays: await _storage.getOpenDays(),
        pastAttempts: await _storage.getReviewAttempts(),
      );
      if (!allowed || !await _isAvailable()) {
        return false;
      }
      // Written before the call so a crash or force-quit cannot turn one
      // attempt into a retry on every launch.
      await _storage.addReviewAttempt(now);
      await _requestReview();
      return true;
    } catch (error) {
      debugPrint('[Review] request skipped: $error');
      return false;
    }
  }
}
