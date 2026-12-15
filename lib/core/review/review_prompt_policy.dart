/// What made the app consider asking for a store review.
enum ReviewTrigger {
  /// An alarm was dismissed from the ring screen: the user is up on time.
  alarmWake,

  /// A normal app launch, for people who do not use the alarm.
  appOpen,
}

/// When to call the platform's own review sheet (SKStoreReviewController on
/// iOS, the Play In-App Review card on Android).
///
/// No question is asked first. Google's In-App Review guide forbids asking
/// "do you like the app?" or "would you give 5 stars?" before or while the
/// card is shown, and App Store guideline 5.6.1 disallows custom review
/// prompts. So the filtering happens here, by timing, not by a pre-question:
/// ask after a moment that went well (an alarm that got the user up on
/// several separate days), never on an arbitrary launch, and rarely.
class ReviewPromptPolicy {
  ReviewPromptPolicy._();

  /// Nobody is asked during their first week.
  static const Duration minInstallAge = Duration(days: 7);

  /// Separate days on which an alarm was dismissed from the ring screen.
  static const int minAlarmWakeDays = 3;

  /// Separate days on which the app was opened (the non-alarm path).
  static const int minOpenDays = 5;

  /// Apple shows its sheet at most 3 times in 365 days, so stay below that.
  static const int maxAttemptsPerYear = 2;

  static const Duration minGapBetweenAttempts = Duration(days: 120);

  static bool shouldRequest({
    required ReviewTrigger trigger,
    required DateTime now,
    required DateTime? firstSeenAt,
    required int alarmWakeDays,
    required int openDays,
    required List<DateTime> pastAttempts,
  }) {
    if (firstSeenAt == null || now.difference(firstSeenAt) < minInstallAge) {
      return false;
    }
    final lastYear = pastAttempts
        .where((a) => now.difference(a) < const Duration(days: 365))
        .toList();
    if (lastYear.length >= maxAttemptsPerYear) {
      return false;
    }
    for (final attempt in pastAttempts) {
      if (now.difference(attempt) < minGapBetweenAttempts) {
        return false;
      }
    }
    return switch (trigger) {
      ReviewTrigger.alarmWake => alarmWakeDays >= minAlarmWakeDays,
      ReviewTrigger.appOpen => openDays >= minOpenDays,
    };
  }
}
