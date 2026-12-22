// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Digital Minaret';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerJumuah => 'Jumuah';

  @override
  String get prayerIftar => 'Iftar';

  @override
  String get prayerSuhoor => 'Suhoor';

  @override
  String get arabicFajr => 'فجر';

  @override
  String get arabicSunrise => 'شروق';

  @override
  String get arabicDhuhr => 'ظهر';

  @override
  String get arabicAsr => 'عصر';

  @override
  String get arabicMaghrib => 'مغرب';

  @override
  String get arabicIsha => 'عشاء';

  @override
  String get arabicJumuah => 'جمعة';

  @override
  String get suhoorEnds => 'SUHOOR ENDS';

  @override
  String get iftarTime => 'IFTAR TIME';

  @override
  String get upNext => 'Up next';

  @override
  String get tomorrow => 'tomorrow';

  @override
  String get nowLabel => 'Now';

  @override
  String timeRemaining(String time) {
    return 'in $time';
  }

  @override
  String get unknown => 'Unknown';

  @override
  String get welcome => 'Welcome';

  @override
  String get welcomeSubtitle =>
      'Set location, calculation method, and madhab to start with accurate prayer times.';

  @override
  String get continueButton => 'Continue';

  @override
  String get getStarted => 'Get Started';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get notNow => 'Not Now';

  @override
  String get submit => 'Submit';

  @override
  String get cancel => 'Cancel';

  @override
  String get download => 'Download';

  @override
  String get retry => 'Retry';

  @override
  String get settings => 'Settings';

  @override
  String get stepLocation => '1. Location';

  @override
  String get useCurrentLocation => 'Use Current Location';

  @override
  String get locationPurpose =>
      'Your location is used to calculate prayer times and the Qibla direction. You can also enter a city yourself.';

  @override
  String get enterLocation => 'Enter Location';

  @override
  String get searchLocation => 'Search Location';

  @override
  String get cityOrAddress => 'City or address';

  @override
  String get noLocationSelected => 'No location selected';

  @override
  String locationSetTo(String cityName) {
    return 'Location set to $cityName. Prayer times refreshed.';
  }

  @override
  String get locationUpdated => 'Location updated and prayer times refreshed.';

  @override
  String get unableToGetLocation =>
      'Unable to get location. Try manual search.';

  @override
  String get stepCalculationMethod => '2. Calculation Method';

  @override
  String get stepAsrMadhab => '3. Asr Madhab';

  @override
  String get stepFullAdhanPack => '4. Full Adhan Pack';

  @override
  String get adhanPackNote =>
      'Notification adhan stays fixed at 30 seconds. This selection is used for full adhan when you tap the notification.';

  @override
  String get methodIsna => 'North America (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'Muslim World League';

  @override
  String get methodTurkeyDiyanet => 'Türkiye Diyanet';

  @override
  String get methodEgyptian => 'Egyptian';

  @override
  String get methodKarachi => 'Karachi (UISC)';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Makkah)';

  @override
  String get methodDubai => 'Dubai (Gulf Region)';

  @override
  String get methodSingapore => 'Singapore / SE Asia';

  @override
  String get methodTehran => 'Tehran (Iran)';

  @override
  String get methodFranceUoif => 'France (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'Non-Hanafi';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get asrMadhab => 'Asr Madhab';

  @override
  String get madhabNonHanafiHint => 'Shafi\'i, Maliki, Hanbali';

  @override
  String get asrMadhabNote =>
      'Hanafi Asr begins later (when an object\'s shadow is twice its length); the other schools begin it earlier (shadow equals the object). Diyanet and most of the world use Non-Hanafi.';

  @override
  String get madhabHanafiConfirmTitle => 'Hanafi Asr';

  @override
  String get madhabHanafiConfirmBody =>
      'In the Hanafi school, the Asr (afternoon) time begins about an hour later than in the other schools. Most official timetables — including Diyanet — use the standard (Non-Hanafi) Asr, so with Hanafi your Asr will look later than those calendars. Do you still want to use the Hanafi Asr?';

  @override
  String get madhabHanafiConfirmAccept => 'Use Hanafi';

  @override
  String get highLatitudeRule => 'High-Latitude Rule';

  @override
  String get highLatitudeRuleNote =>
      'Only affects Fajr and Isha in summer at far-northern latitudes (e.g. northern Europe), where true twilight may not occur. Leave on Automatic unless your local mosque differs.';

  @override
  String get hlrAuto => 'Automatic (recommended)';

  @override
  String get hlrAutoHint => 'Best rule for your method';

  @override
  String get hlrAngle => 'Angle-based';

  @override
  String get hlrAngleHint => 'Proportional to the short night';

  @override
  String get hlrSeventh => 'One-seventh of night';

  @override
  String get hlrSeventhHint => 'Fixed 1/7 of the night';

  @override
  String get hlrMidnight => 'Middle of night';

  @override
  String get hlrMidnightHint => 'Midpoint between sunset and sunrise';

  @override
  String get hlrNearestDay => 'Diyanet';

  @override
  String get hlrNearestDayHint => 'Diyanet high-latitude estimate';

  @override
  String get timeFormat => 'Time Format';

  @override
  String get tfSystem => 'Automatic (device)';

  @override
  String get tfH12 => '12-hour (AM/PM)';

  @override
  String get tfH24 => '24-hour';

  @override
  String get advancedSettings => 'Advanced';

  @override
  String get fineTuneTitle => 'Fine-tune times (min)';

  @override
  String get fineTuneNote =>
      'Shift any prayer by a few minutes to match your local mosque or calendar.';

  @override
  String get scrollForAllTimes => 'All prayer times below';

  @override
  String get location => 'Location';

  @override
  String get calculation => 'Calculation';

  @override
  String get notifications => 'Notifications';

  @override
  String get adhanAudio => 'Adhan Audio';

  @override
  String get supportAndTrust => 'Support & Trust';

  @override
  String get permissionNeeded => 'Permission Needed';

  @override
  String get pleaseAllowNotifications =>
      'Please allow notifications in iPhone Settings.';

  @override
  String get fullAdhanOnNotificationTap => 'Full adhan on notification tap';

  @override
  String get playDuaAfterAdhan => 'Play dua after adhan';

  @override
  String get lockScreenTimeline => 'Lock screen prayer timeline';

  @override
  String get whatsNewTitle => 'What\'s new';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'Lock screen prayer timeline: see your prayer day at a glance on the lock screen and Dynamic Island. You can turn it off anytime in Settings → Lock screen prayer timeline.';

  @override
  String get whatsNewLockStepTitle => 'On your lock screen';

  @override
  String get whatsNewLockStepBody =>
      'Your prayer day at a glance — current prayer, timeline, and a live countdown to the next one. Updates while your phone stays locked.';

  @override
  String get whatsNewSettingsStepTitle => 'Turn it off anytime';

  @override
  String get whatsNewSettingsStepBody =>
      'Open Settings and toggle off ‘Lock screen prayer timeline’ if you don\'t want the activity on your lock screen.';

  @override
  String get whatsNewNext => 'Next';

  @override
  String get whatsNewGotIt => 'Got it';

  @override
  String adhanPackLabel(String packName) {
    return 'Adhan Pack: $packName';
  }

  @override
  String get adhanPacks => 'Adhan Packs';

  @override
  String get downloadAdhanPack => 'Download Adhan Pack';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return '$packName will be downloaded to your device. Continue?';
  }

  @override
  String get downloadingAdhanPack => 'Downloading adhan pack...';

  @override
  String downloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String packDownloaded(String packName) {
    return '$packName downloaded.';
  }

  @override
  String get sendFeedback => 'Send Feedback';

  @override
  String get sendFeedbackSubtitle => 'Open a quick form';

  @override
  String get widgetSetup => 'Widget Setup';

  @override
  String get widgetSetupSubtitle =>
      'How to add and refresh the live home screen widget.';

  @override
  String get privacyNotes => 'Privacy Notes';

  @override
  String get privacyNotesSubtitle => 'Read how data is handled on-device.';

  @override
  String get qurbTileTitle => 'Qurb: Dhikr & Tasbih';

  @override
  String get qurbTileSubtitle => 'Our other app for dhikr and tasbih counting';

  @override
  String get thankYouForUsing => 'Thank you for using Digital Minaret.';

  @override
  String get appAlwaysFree =>
      'This app will always stay ad-free and free to use.';

  @override
  String get rateDigitalMinaret => 'Rate Digital Minaret';

  @override
  String get couldNotOpenLink => 'Could not open link on this device.';

  @override
  String couldNotPlayPreview(String error) {
    return 'Could not play adhan preview: $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return 'Notifications could not be fully scheduled: $error';
  }

  @override
  String couldNotContinue(String error) {
    return 'Could not continue. Please try again. ($error)';
  }

  @override
  String get hadithOfTheDay => 'Hadith of the Day';

  @override
  String get ramadanDua => 'Ramadan Dua';

  @override
  String get verseFromQuran => 'Verse from the Quran';

  @override
  String get hadithBody =>
      'The month of Ramadan has come to you, a blessed month which Allah has obligated you to fast. (Nasa\'i)';

  @override
  String get duaBody =>
      'O Allah, I ask You for Your love, and the love of those who love You, and the deeds that bring me closer to Your love.';

  @override
  String get verseBody =>
      'O you who have believed, decreed upon you is fasting as it was decreed upon those before you that you may become righteous. (Al-Baqarah 2:183)';

  @override
  String get purchaseDidNotComplete => 'Purchase did not complete.';

  @override
  String get thankYou => 'Thank You';

  @override
  String get feedbackSubject => 'Feedback for Digital Minaret';

  @override
  String get mailCouldNotBeOpened => 'Mail app could not be opened.';

  @override
  String get openMailApp => 'Open Mail App';

  @override
  String get subject => 'Subject';

  @override
  String get yourFeedback => 'Your feedback';

  @override
  String get feedbackHint =>
      'This opens your default mail app with prefilled fields.';

  @override
  String get privacyNoAccountRequired => 'No account required';

  @override
  String get privacyNoAccountBody =>
      'You can use the app without creating an account or sharing personal profile data.';

  @override
  String get privacyLocationOnDevice => 'Location stays on device';

  @override
  String get privacyLocationBody =>
      'Location is used only to calculate prayer times and is stored locally on your phone.';

  @override
  String get privacyNoAds => 'No ads, no trackers';

  @override
  String get privacyNoAdsBody =>
      'The app has no advertising SDK and no analytics tracking by default.';

  @override
  String get privacyNotificationsLocal => 'Notifications are local';

  @override
  String get privacyNotificationsBody =>
      'Prayer notifications are scheduled and triggered directly on device.';

  @override
  String get privacyFeedbackOptIn => 'Feedback is opt-in';

  @override
  String get privacyFeedbackBody =>
      'If you tap feedback, your default mail app opens. Nothing is sent automatically.';

  @override
  String get widgetSetupTitle => 'Widget Setup';

  @override
  String get widgetLiveTitle => 'Live Widget';

  @override
  String get widgetLiveBody =>
      'The widget shows current prayer, next prayer and remaining time. Data updates when app calculates/syncs prayer times, and timeline refreshes each minute.';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'Long press Home Screen > + > Digital Minaret > choose size > Add Widget.\nIf it does not appear after an update: remove widget, open app once, then add again.';

  @override
  String get widgetAndroidTitle => 'Android';

  @override
  String get widgetAndroidBody =>
      'Long press Home Screen > Widgets > Digital Minaret.\nIf stale: remove/re-add widget and open app once to push fresh times.';

  @override
  String get widgetTypographyTitle => 'Typography';

  @override
  String get widgetTypographyBody =>
      'Widget typography is aligned with app style (Cinzel + Manrope) on both iOS and Android.';

  @override
  String get language => 'Language';

  @override
  String get hijriMuharram => 'Muharram';

  @override
  String get hijriSafar => 'Safar';

  @override
  String get hijriRabiAwwal => 'Rabi al-Awwal';

  @override
  String get hijriRabiThani => 'Rabi al-Thani';

  @override
  String get hijriJumadaAwwal => 'Jumada al-Awwal';

  @override
  String get hijriJumadaThani => 'Jumada al-Thani';

  @override
  String get hijriRajab => 'Rajab';

  @override
  String get hijriShaaban => 'Shaaban';

  @override
  String get hijriRamadan => 'Ramadan';

  @override
  String get hijriShawwal => 'Shawwal';

  @override
  String get hijriDhuAlQadah => 'Dhu al-Qadah';

  @override
  String get hijriDhuAlHijjah => 'Dhu al-Hijjah';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return '$day $month $year AH';
  }

  @override
  String get eidAlFitr => 'Eid al-Fitr Prayer';

  @override
  String get eidAlAdha => 'Eid al-Adha Prayer';

  @override
  String get qibla => 'Qibla';

  @override
  String get towardsTheQibla => 'TOWARDS THE QIBLA';

  @override
  String get compassNotAvailable =>
      'Compass sensor not available on this device.';

  @override
  String get locationRequiredForQibla =>
      'Location is required to determine Qibla direction.';

  @override
  String get paTitle => 'Prayer Alarm';

  @override
  String get paHowItWorks => 'How does the alarm work?';

  @override
  String get paTahajjudAlarm => 'Tahajjud Alarm';

  @override
  String get paSabahAlarm => 'Morning Alarm';

  @override
  String get paPresetLastThird => 'Last third of the night';

  @override
  String get paPresetLastThirdSubtitle => 'Recommended wake time';

  @override
  String get paPresetLastSixth => 'Last sixth of the night';

  @override
  String get paPresetLastSixthSubtitle => 'Short tahajjud / latest wake';

  @override
  String get paBadgeMostVirtuous => 'MOST VIRTUOUS TIME';

  @override
  String get paCustomTime => 'Custom time';

  @override
  String paRangeBetween(String start, String end) {
    return 'Between $start and $end';
  }

  @override
  String get paSelect => 'Select';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return 'Sunrise $shuruq · latest $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return '$minutes min before sunrise';
  }

  @override
  String paMinutesBeforeFajr(int minutes) {
    return '$minutes min before Fajr';
  }

  @override
  String paTahajjudFajrInfo(String fajr) {
    return 'Fajr $fajr';
  }

  @override
  String get paSaved => 'Your alarm settings are saved.';

  @override
  String get paSave => 'Save';

  @override
  String paClampedNotice(String time) {
    return 'Your time was adjusted to the allowed range: $time';
  }

  @override
  String get paTooShortTahajjud =>
      'This night is too short to set a custom Tahajjud time.';

  @override
  String get paTooShortSabah =>
      'The gap between Fajr and sunrise is too short for a custom time.';

  @override
  String get paNeedLocation =>
      'Set your location first, then you can set an alarm.';

  @override
  String get paGuideTitle => 'Alarm Guide';

  @override
  String get paGuideIntro =>
      'The night runs from the evening adhan to the dawn adhan and is divided into parts. The alarm wakes you in the right part.';

  @override
  String get paNightJourney => 'The Night\'s Journey';

  @override
  String get paMarkerEvening => 'Evening';

  @override
  String get paMarkerFajr => 'Fajr';

  @override
  String get paGuideAlarmTeaser =>
      'Snooze, the walking task, emergency alert and the Fajr handover';

  @override
  String get paAlarmBlock1Heading => 'Dismiss by walking';

  @override
  String get paAlarmBlock1Body =>
      'To stop the alarm you must actually get up and take a few steps. A single shake or unlocking the screen is not enough. This module only confirms that you got up; it does not detect prayer.';

  @override
  String get paAlarmBlock2Heading => 'Smart snooze';

  @override
  String get paAlarmBlock2Body =>
      'As time runs short the snooze interval shortens; after three snoozes it rings only at one-minute intervals. In the last 10 minutes snooze is disabled entirely.';

  @override
  String get paAlarmBlock3Heading => 'Emergency alert';

  @override
  String get paAlarmBlock3Body =>
      'When the final minutes arrive and you are still in bed, the alarm escalates to its highest level and warns you in a way you cannot miss.';

  @override
  String get paAlarmBlock4Heading => 'Fajr handover';

  @override
  String get paAlarmBlock4Body =>
      'When Fajr begins the Tahajjud cycle closes and control passes to the morning alarm.';

  @override
  String get paRingTahajjudHeadline => 'Tahajjud time';

  @override
  String get paRingSabahHeadline => 'Morning prayer';

  @override
  String paRingTimeToFajr(String time) {
    return 'Time to Fajr: $time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return 'Time to sunrise: $time';
  }

  @override
  String get paRingEmergency =>
      'URGENT: time is running out and you are still in bed!';

  @override
  String get paRingWalkToStop => 'Walk to dismiss the alarm';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total steps';
  }

  @override
  String get paRingNotShake =>
      'A single shake or unlocking the screen is not enough.';

  @override
  String get paRingSnooze => 'Snooze';

  @override
  String get paRingSnoozeShort => 'Snooze (1 min)';

  @override
  String get paRingSnoozeOff => 'Snooze off';

  @override
  String get paRingSnoozeDenied =>
      'Time is short — snooze is off. Please get up and walk.';

  @override
  String get paNotifChannelDesc => 'Tahajjud and morning prayer alarms';

  @override
  String get paNotifTahajjudBody =>
      'Get up — there is time for the night prayer. Walk to dismiss.';

  @override
  String get paNotifSabahBody =>
      'Sunrise is near. Get up for the morning prayer; walk to dismiss.';

  @override
  String get paMissedTahajjud => 'You missed Tahajjud — you are up for Fajr.';

  @override
  String get paSettingsSubtitle =>
      'An alarm that gets you out of bed for Tahajjud and Fajr';

  @override
  String get paSettingsHowItWorksSubtitle =>
      'Night division, the walking task and the Fajr handover';

  @override
  String get paRepeat => 'Repeat';

  @override
  String get paEveryDay => 'Every day';

  @override
  String get paRequireWalk => 'Walk to dismiss';

  @override
  String get paRequireWalkSubtitle => 'Get out of bed by walking a few steps';

  @override
  String get paRingDismiss => 'Dismiss';

  @override
  String get paDemoTitle => 'Test the alarm';

  @override
  String get paDemoSubtitle =>
      'Schedule a one-off alarm to check it works on this device';

  @override
  String get paDemoIn10s => 'In 10s';

  @override
  String get paDemoIn1m => 'In 1 min';

  @override
  String get paDemoScheduled =>
      'Test alarm set. Lock your screen — it will ring shortly.';

  @override
  String get paAlarmSound => 'Alarm sound';

  @override
  String get paSoundClassic => 'Classic';

  @override
  String get paSoundChime => 'Chime';

  @override
  String get paSoundPulse => 'Pulse';

  @override
  String get paSoundMarimba => 'Marimba';

  @override
  String get paSoundDigital => 'Digital';

  @override
  String get paSoundKalimba => 'Kalimba';

  @override
  String get paSoundHarp => 'Harp';

  @override
  String get paSoundBirdsong => 'Birdsong';

  @override
  String get paSoundGentle => 'Gentle rise';

  @override
  String get paSoundRipple => 'Ripple';

  @override
  String get paSoundLoud => 'Loud';

  @override
  String get paGaitUnavailable => 'Steps can\'t be detected — dismiss manually';

  @override
  String get premium => 'Premium';

  @override
  String get premiumSubtitle =>
      'Support the app — all features stay free for everyone.';

  @override
  String get premiumExplanation =>
      'Digital Minaret is completely free: no ads, no locked features — and it will stay that way. Premium does not unlock anything. Your subscription helps cover server, maintenance and development costs, and you receive a Supporter badge as a thank you.';

  @override
  String premiumPerYear(String price) {
    return '$price / year';
  }

  @override
  String get premiumJoin => 'Join Premium';

  @override
  String get premiumActiveTitle => 'You are a Supporter';

  @override
  String get premiumActiveMessage =>
      'Thank you for supporting Digital Minaret. Your contribution helps cover server and development costs and keeps the app free for everyone.';

  @override
  String get supporterBadge => 'Supporter';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get restoreDone => 'Your purchases have been restored.';

  @override
  String get restoreNone => 'No previous purchase was found.';

  @override
  String get manageSubscription => 'Manage Subscription';

  @override
  String get premiumUnavailable =>
      'Premium is currently unavailable. Please try again later.';

  @override
  String get premiumLegal =>
      'Renews yearly. You can cancel anytime from your store account settings.';

  @override
  String get termsOfUse => 'Terms of Use (EULA)';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get rateCardBody =>
      'Digital Minaret is ad-free and free. A few words from you on the Store help someone else find it.';

  @override
  String get rateCardButton => 'Leave a Review';

  @override
  String get premiumPromptBody =>
      'Digital Minaret is, and will always be, completely free — Premium doesn\'t unlock anything new. If you\'d like to help cover the servers, maintenance, and continued development of apps like this one, becoming a Premium supporter is a small, optional way to do that. No pressure at all — thank you for using the app either way.';

  @override
  String get premiumPromptCta => 'See Premium';

  @override
  String get paPrayerTimesAlarm => 'Prayer time alarms';

  @override
  String get paPrayerTimesAlarmSubtitle =>
      'Optional: a plain alarm at the prayers you pick. No walking needed.';

  @override
  String get paPrayerAlarmLead => 'Ring';

  @override
  String get paPrayerAlarmOnTime => 'On time';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return 'Time for $prayer';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayer in $minutes min';
  }

  @override
  String get paAlarmKitDenied =>
      'Saved. To ring in Silent mode, allow Alarms for Digital Minaret in Settings.';

  @override
  String get paEdit => 'Edit';

  @override
  String get paAutoSave => 'Changes are saved automatically';

  @override
  String get paNoPrayersPicked => 'No prayers picked';

  @override
  String get paRingDhikrToStop => 'Count dhikr to stop';

  @override
  String get paDhikrTapHint => 'Tap the screen each time you say it';

  @override
  String paDhikrPace(int count) {
    return 'No rushing · at most $count every 10 seconds';
  }

  @override
  String get paDhikrTooFast =>
      'Too fast, so the count was reset. Say the dhikr with each tap.';

  @override
  String get paDhikrDoneTitle => 'May Allah accept it';

  @override
  String get paDhikrDoneBody => 'The alarm is off. Have a blessed prayer.';

  @override
  String get paDhikrQurbTitle => 'This counter comes from Qurb';

  @override
  String get paDhikrQurbBody => 'Try Qurb for your daily dhikr and goals.';

  @override
  String get paDhikrQurbButton => 'Get';

  @override
  String get paDhikrClose => 'Close';

  @override
  String get paMissionTitle => 'How should it stop?';

  @override
  String get paMissionNone => 'Normal';

  @override
  String get paMissionNoneSub => 'Tap to stop, snooze on';

  @override
  String get paMissionWalk => 'Walk';

  @override
  String get paMissionDhikr => 'Dhikr';

  @override
  String get paMissionDhikrSub => 'Count a random dhikr each time (33–129)';

  @override
  String get paMissionSink => 'Sink';

  @override
  String get paMissionSinkSub => 'A photo of your sink with the water running';

  @override
  String get paMissionSoon => 'Soon';

  @override
  String get paDhikrMeaning1 =>
      'Glory be to Allah and praise be to Him; glory be to Allah, the Most Great.';

  @override
  String get paDhikrMeaning2 =>
      'There is no god but You, glory be to You; truly I have been among the wrongdoers. (Al-Anbiya 87)';

  @override
  String get paDhikrMeaning3 => 'There is no god but Allah.';

  @override
  String get paDhikrMeaning4 =>
      'O Allah, send blessings upon our master Muhammad.';

  @override
  String get paDhikrMeaning5 => 'I seek Allah\'s forgiveness.';

  @override
  String get paDhikrMeaning6 =>
      'Glory be to Allah, free of every imperfection.';

  @override
  String get paDhikrMeaning7 => 'All praise belongs to Allah.';

  @override
  String get paDhikrMeaning8 => 'Allah is the Greatest.';

  @override
  String get paDhikrMeaning9 => 'O Allah, the Most Subtle and Kind.';

  @override
  String get paDhikrMeaning10 => 'Prayer is better than sleep.';

  @override
  String get paSuggestCardTitle => 'Have a way to wake up for prayer?';

  @override
  String get paSuggestCardBody =>
      'Suggest it. The best ideas may become new ways to stop the alarm.';

  @override
  String get paSuggestTitle => 'Suggest a method';

  @override
  String get paSuggestIntro =>
      'What helps you get up for prayer? Share it with us. Ideas that work for many people may become new ways to stop the alarm.';

  @override
  String get paSuggestKindLabel => 'What kind of method?';

  @override
  String get paSuggestKindTask => 'A task';

  @override
  String get paSuggestKindSound => 'A sound';

  @override
  String get paSuggestKindHabit => 'A habit';

  @override
  String get paSuggestKindOther => 'Other';

  @override
  String get paSuggestMethodLabel => 'Your method in one line';

  @override
  String get paSuggestMethodHint => 'e.g. Make wudu before stopping the alarm';

  @override
  String get paSuggestDetailsLabel => 'How does it work? (optional)';

  @override
  String get paSuggestNameLabel => 'Your name (optional)';

  @override
  String get paSuggestSend => 'Open mail to send';

  @override
  String get paSuggestNote =>
      'Your mail app opens with everything filled in; just tap Send.';

  @override
  String get paRingSinkToStop => 'Go to the sink to stop';

  @override
  String get paSinkSetupTitle => 'Your sink';

  @override
  String get paSinkSetupIntro =>
      'Take 3 photos of the sink where you make wudu. When the alarm rings, you\'ll photograph it again and let the water run.';

  @override
  String get paSinkShot1 => 'Light on, from the front';

  @override
  String get paSinkShot2 => 'One step to the side';

  @override
  String get paSinkShot3 => 'Dim light, as at night';

  @override
  String get paSinkTapToShoot => 'Tap to take';

  @override
  String get paSinkPrivacy =>
      'Keep the faucet and basin in view. The photos never leave your phone.';

  @override
  String get paSinkSave => 'Save';

  @override
  String get paSinkChange => 'Sink photos · Change';

  @override
  String get paSinkTryTitle => 'Try it before the alarm';

  @override
  String get paSinkTryPhoto => 'Try a photo';

  @override
  String get paSinkTryWater => 'Try the water';

  @override
  String get paSinkTryMatch => 'That\'s your sink';

  @override
  String get paSinkTryNoMatch => 'That doesn\'t look like your sink';

  @override
  String paSinkScore(String score, String limit) {
    return 'Difference $score · limit $limit';
  }

  @override
  String paSinkWaterLevel(int percent) {
    return 'Water sound: $percent%';
  }

  @override
  String get paSinkCameraDenied =>
      'Camera access is off. Turn it on in Settings › Digital Minaret.';

  @override
  String get paSinkMicDenied =>
      'Microphone access is off, so the water can\'t be heard. Turn it on in Settings › Digital Minaret.';

  @override
  String get paSinkNotSetUp =>
      'Sink photos are missing, so this alarm stops with a tap.';

  @override
  String paSinkStep(int n) {
    return 'Step $n of 2';
  }

  @override
  String get paSinkGoTitle => 'Go to the sink and turn on the water';

  @override
  String get paSinkGoBody =>
      'Then photograph the sink from the angle of your saved photos.';

  @override
  String get paSinkOpenCamera => 'Open camera';

  @override
  String get paSinkChecking => 'Checking…';

  @override
  String get paSinkNoMatch =>
      'This doesn\'t look like your sink. Try again from the angle of your saved photos.';

  @override
  String get paSinkSkipPhoto => 'Photo not working? Go to the water step';

  @override
  String get paSinkRecognized => 'Sink recognized';

  @override
  String get paSinkListening => 'Listening for running water…';

  @override
  String get paSinkListeningBody =>
      'Hold the phone near the faucet. The alarm is quiet while it listens.';

  @override
  String get paSinkNoWater =>
      'I couldn\'t hear water. Open the faucet a little more.';

  @override
  String get paSinkListenAgain => 'Listen again';

  @override
  String get paSinkDoneTitle => 'The water is running';

  @override
  String get paSinkDoneBody =>
      'The alarm is off. Make your wudu; the prayer is waiting.';

  @override
  String get homeLayout => 'Home screen';

  @override
  String get homeLayoutPickerTitle => 'Choose your home screen';

  @override
  String get homeLayoutNextFocus => 'Next prayer first';

  @override
  String get homeLayoutNextFocusDesc =>
      'The next prayer is large; the current one sits small above it.';

  @override
  String get homeLayoutCurrentFocus => 'Current prayer first';

  @override
  String get homeLayoutCurrentFocusDesc =>
      'The current prayer is large; the next one sits small below it.';

  @override
  String get homeLayoutClassic => 'Classic';

  @override
  String get homeLayoutClassicDesc =>
      'The original look: the current prayer large, the next one in a single line.';

  @override
  String get homeLayoutAllTimes => 'All times at once';

  @override
  String get homeLayoutAllTimesDesc =>
      'Every prayer time on one screen, no scrolling.';

  @override
  String get homeLayoutSelected => 'Selected';

  @override
  String get homeLayoutUse => 'Use this layout';

  @override
  String get homeLayoutSwipeHint => 'Swipe for more layouts';

  @override
  String get homeLayoutDay => 'Day';

  @override
  String get homeLayoutNight => 'Night';

  @override
  String get settingOn => 'On';

  @override
  String get settingOff => 'Off';

  @override
  String get holyDayThreeMonths => 'The Three Holy Months Begin';

  @override
  String get holyDayRegaib => 'Laylat al-Raghaib';

  @override
  String get holyDayMirac => 'Laylat al-Miraj';

  @override
  String get holyDayBerat => 'Laylat al-Bara’at';

  @override
  String get holyDayRamadanStart => 'First Day of Ramadan';

  @override
  String get holyDayKadir => 'Laylat al-Qadr';

  @override
  String get holyDayEidFitr => 'Eid al-Fitr';

  @override
  String get holyDayEidAdha => 'Eid al-Adha';

  @override
  String get holyDayHijriNewYear => 'Islamic New Year';

  @override
  String get holyDayAshura => 'Day of Ashura';

  @override
  String get holyDayMevlid => 'Mawlid al-Nabi';

  @override
  String holyDayNightOf(String date) {
    return '$date, evening';
  }

  @override
  String get holyDayGreetKandil => 'A blessed night to you';

  @override
  String get holyDayGreetKadir => 'A blessed Laylat al-Qadr to you';

  @override
  String get holyDayGreetRamadan => 'Ramadan Mubarak';

  @override
  String get holyDayGreetEid => 'Eid Mubarak';

  @override
  String get holyDayGreetNewYear => 'A blessed new Hijri year';

  @override
  String get holyDayGreetAshura => 'A blessed Day of Ashura';

  @override
  String get holyDayGreetThreeMonths => 'Blessed three months to you';

  @override
  String get holyDayBodyNight =>
      'Take a few minutes for yourself tonight: a short prayer, a sincere dua, a little reflection.';

  @override
  String get holyDayBodyDay =>
      'Give your heart a few minutes today: a short prayer, a sincere dua, a little reflection.';

  @override
  String get holyDayThreeMonthsBegan =>
      'The three holy months began today: Rajab, Sha’ban and Ramadan.';

  @override
  String get holyDayContinue => 'Continue';

  @override
  String get holyDaySetNightAlarm => 'Set an alarm for tonight';

  @override
  String holyDayNotifTonight(String name) {
    return 'Tonight: $name';
  }

  @override
  String get imsakiyeTitle => 'Imsakiye';

  @override
  String imsakiyeRamadanYear(int year) {
    return 'Ramadan $year';
  }

  @override
  String imsakiyeDayOf(int day) {
    return 'Day $day of Ramadan';
  }

  @override
  String get imsakiyeUntilImsak => 'Until imsak';

  @override
  String get imsakiyeUntilIftar => 'Until iftar';

  @override
  String imsakiyeUntilRamadan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to Ramadan',
      one: '1 day to Ramadan',
    );
    return '$_temp0';
  }

  @override
  String imsakiyeStarts(String date) {
    return 'Begins $date';
  }

  @override
  String get imsakiyeImsak => 'Imsak';

  @override
  String get imsakiyeIftar => 'Iftar';

  @override
  String get imsakiyeColDay => 'Day';

  @override
  String get imsakiyeAccepted => 'May Allah accept your fasts';

  @override
  String get sahurAlarmTitle => 'Suhoor alarm';

  @override
  String get sahurAlarmSubtitle =>
      'Rings every night of Ramadan, before imsak.';

  @override
  String sahurAlarmNext(String when) {
    return 'Next: $when';
  }

  @override
  String get sahurLeadTitle => 'How long before imsak?';

  @override
  String sahurLeadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sahurRingHeadline => 'Suhoor Time';

  @override
  String sahurRingTimeToImsak(String time) {
    return 'Time to imsak: $time';
  }

  @override
  String get sahurNotifBody => 'Time to get up for suhoor.';

  @override
  String kadirInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to Laylat al-Qadr',
      one: 'Laylat al-Qadr is tomorrow night',
    );
    return '$_temp0';
  }

  @override
  String holyDayNotifTomorrow(String name) {
    return 'Tomorrow: $name';
  }

  @override
  String holyDayNotifInDays(String name, int days) {
    return 'In $days days: $name';
  }
}
