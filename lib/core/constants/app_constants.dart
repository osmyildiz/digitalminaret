import '../enums/calculation_method.dart';

class AppConstants {
  static const CalculationMethod defaultCalculationMethod =
      CalculationMethod.isna;

  static const String locationStorageKey = 'location';
  static const String settingsStorageKey = 'settings';
  static const String prayerTimesStorageKey = 'prayer_times';
  static const String appOpenCountKey = 'app_open_count';
  static const String hasRatedKey = 'has_rated';
  static const String lastPremiumPromptOpenCountKey =
      'last_premium_prompt_open_count';
  static const String timezoneOffsetMinutesKey = 'timezone_offset_minutes';
  static const String lastSeenOnboardingVersionKey =
      'last_seen_onboarding_version';

  // Bumped when there is a "what's new" announcement returning users
  // should see once. Fresh installs go through OnboardingScreen as
  // before and have this value written on completion. Returning users
  // (location already saved) whose stored value is below this see a
  // one-time "what's new" sheet on Home and then have it written on
  // dismissal. To re-announce a future feature, bump this and update
  // the whatsNew* l10n strings.
  static const int currentOnboardingVersion = 2;

  static const int ratePromptFirstOpen = 11;
  static const int ratePromptInterval = 11;

  static bool shouldShowRatePrompt({
    required int appOpenCount,
    required bool hasRated,
  }) {
    if (hasRated || appOpenCount < ratePromptFirstOpen) {
      return false;
    }
    return (appOpenCount - ratePromptFirstOpen) % ratePromptInterval == 0;
  }

  // Offset from the rate prompt's cadence so the two never land on the same
  // app open. Kept separate from ratePrompt* so tuning one never nudges the
  // other.
  static const int premiumPromptFirstOpen = 6;
  static const int premiumPromptInterval = 16;

  static bool shouldShowPremiumPrompt({
    required int appOpenCount,
    required int? lastShownAtOpenCount,
  }) {
    if (appOpenCount < premiumPromptFirstOpen) {
      return false;
    }
    if (lastShownAtOpenCount == null) {
      return true;
    }
    return appOpenCount - lastShownAtOpenCount >= premiumPromptInterval;
  }

  static const String feedbackEmail = 'osmyildiz1@gmail.com';
  static const String privacyNotesUrl = 'https://example.com/privacy';
  static const String iosStoreRatingUrl =
      'https://apps.apple.com/us/app/digital-minaret-prayer/id6759538454';
  static const String androidStoreRatingUrl =
      'https://play.google.com/store/apps/details?id=com.osmyildiz.digitalminaret';

  // RevenueCat / In-App Purchase
  static const String premiumYearlyProductId = 'premium_yearly';
  static const String premiumEntitlementId = 'premium';
  static const String iosManageSubscriptionsUrl =
      'https://apps.apple.com/account/subscriptions';
  static const String androidManageSubscriptionsUrl =
      'https://play.google.com/store/account/subscriptions';
  // Required next to any subscription offer (App Store guideline 3.1.2).
  static const String termsOfUseUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
  static const String privacyPolicyUrl =
      'https://digitalminaret.osmanyildizlab.com/privacy';

  // Cross-promotion: our other app, Qurb (dhikr & tasbih counter).
  static const String qurbIosStoreUrl =
      'https://apps.apple.com/tr/app/id6783182023';
  static const String qurbAndroidStoreUrl =
      'https://play.google.com/store/apps/details?id=com.zikirapp.mobile';

  // RevenueCat public SDK key (iOS)
  static const String revenueCatAppleApiKey = 'appl_NJIQQXkNIBesVsmdLXiWotdfoNA';
  static const String revenueCatGoogleApiKey = String.fromEnvironment(
    'RC_GOOGLE_API_KEY',
    defaultValue: 'goog_mnilHnEEJdcbPyIErYCONzNvffW',
  );
}
