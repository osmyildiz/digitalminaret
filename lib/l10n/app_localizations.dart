import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fa'),
    Locale('fr'),
    Locale('id'),
    Locale('ja'),
    Locale('tr'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Minaret'**
  String get appTitle;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @prayerJumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumuah'**
  String get prayerJumuah;

  /// No description provided for @prayerIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get prayerIftar;

  /// No description provided for @prayerSuhoor.
  ///
  /// In en, this message translates to:
  /// **'Suhoor'**
  String get prayerSuhoor;

  /// No description provided for @arabicFajr.
  ///
  /// In en, this message translates to:
  /// **'فجر'**
  String get arabicFajr;

  /// No description provided for @arabicSunrise.
  ///
  /// In en, this message translates to:
  /// **'شروق'**
  String get arabicSunrise;

  /// No description provided for @arabicDhuhr.
  ///
  /// In en, this message translates to:
  /// **'ظهر'**
  String get arabicDhuhr;

  /// No description provided for @arabicAsr.
  ///
  /// In en, this message translates to:
  /// **'عصر'**
  String get arabicAsr;

  /// No description provided for @arabicMaghrib.
  ///
  /// In en, this message translates to:
  /// **'مغرب'**
  String get arabicMaghrib;

  /// No description provided for @arabicIsha.
  ///
  /// In en, this message translates to:
  /// **'عشاء'**
  String get arabicIsha;

  /// No description provided for @arabicJumuah.
  ///
  /// In en, this message translates to:
  /// **'جمعة'**
  String get arabicJumuah;

  /// No description provided for @suhoorEnds.
  ///
  /// In en, this message translates to:
  /// **'SUHOOR ENDS'**
  String get suhoorEnds;

  /// No description provided for @iftarTime.
  ///
  /// In en, this message translates to:
  /// **'IFTAR TIME'**
  String get iftarTime;

  /// Small label above the next prayer on the home hero (the next time may be sunrise, so it is not 'next prayer').
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get tomorrow;

  /// Prefix for the prayer period we are currently in.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowLabel;

  /// Countdown chip under the highlighted next prayer.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String timeRemaining(String time);

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set location, calculation method, and madhab to start with accurate prayer times.'**
  String get welcomeSubtitle;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get notNow;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @stepLocation.
  ///
  /// In en, this message translates to:
  /// **'1. Location'**
  String get stepLocation;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current Location'**
  String get useCurrentLocation;

  /// No description provided for @locationPurpose.
  ///
  /// In en, this message translates to:
  /// **'Your location is used to calculate prayer times and the Qibla direction. You can also enter a city yourself.'**
  String get locationPurpose;

  /// No description provided for @enterLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter Location'**
  String get enterLocation;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search Location'**
  String get searchLocation;

  /// No description provided for @cityOrAddress.
  ///
  /// In en, this message translates to:
  /// **'City or address'**
  String get cityOrAddress;

  /// No description provided for @noLocationSelected.
  ///
  /// In en, this message translates to:
  /// **'No location selected'**
  String get noLocationSelected;

  /// No description provided for @locationSetTo.
  ///
  /// In en, this message translates to:
  /// **'Location set to {cityName}. Prayer times refreshed.'**
  String locationSetTo(String cityName);

  /// No description provided for @locationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location updated and prayer times refreshed.'**
  String get locationUpdated;

  /// No description provided for @unableToGetLocation.
  ///
  /// In en, this message translates to:
  /// **'Unable to get location. Try manual search.'**
  String get unableToGetLocation;

  /// No description provided for @stepCalculationMethod.
  ///
  /// In en, this message translates to:
  /// **'2. Calculation Method'**
  String get stepCalculationMethod;

  /// No description provided for @stepAsrMadhab.
  ///
  /// In en, this message translates to:
  /// **'3. Asr Madhab'**
  String get stepAsrMadhab;

  /// No description provided for @stepFullAdhanPack.
  ///
  /// In en, this message translates to:
  /// **'4. Full Adhan Pack'**
  String get stepFullAdhanPack;

  /// No description provided for @adhanPackNote.
  ///
  /// In en, this message translates to:
  /// **'Notification adhan stays fixed at 30 seconds. This selection is used for full adhan when you tap the notification.'**
  String get adhanPackNote;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'North America (ISNA)'**
  String get methodIsna;

  /// No description provided for @methodMuslimWorldLeague.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMuslimWorldLeague;

  /// No description provided for @methodTurkeyDiyanet.
  ///
  /// In en, this message translates to:
  /// **'Türkiye Diyanet'**
  String get methodTurkeyDiyanet;

  /// No description provided for @methodEgyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian'**
  String get methodEgyptian;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi (UISC)'**
  String get methodKarachi;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura (Makkah)'**
  String get methodUmmAlQura;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai (Gulf Region)'**
  String get methodDubai;

  /// No description provided for @methodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore / SE Asia'**
  String get methodSingapore;

  /// No description provided for @methodTehran.
  ///
  /// In en, this message translates to:
  /// **'Tehran (Iran)'**
  String get methodTehran;

  /// No description provided for @methodFranceUoif.
  ///
  /// In en, this message translates to:
  /// **'France (UOIF 12°)'**
  String get methodFranceUoif;

  /// No description provided for @madhabNonHanafi.
  ///
  /// In en, this message translates to:
  /// **'Non-Hanafi'**
  String get madhabNonHanafi;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get madhabHanafi;

  /// No description provided for @asrMadhab.
  ///
  /// In en, this message translates to:
  /// **'Asr Madhab'**
  String get asrMadhab;

  /// No description provided for @madhabNonHanafiHint.
  ///
  /// In en, this message translates to:
  /// **'Shafi\'i, Maliki, Hanbali'**
  String get madhabNonHanafiHint;

  /// No description provided for @asrMadhabNote.
  ///
  /// In en, this message translates to:
  /// **'Hanafi Asr begins later (when an object\'s shadow is twice its length); the other schools begin it earlier (shadow equals the object). Diyanet and most of the world use Non-Hanafi.'**
  String get asrMadhabNote;

  /// No description provided for @madhabHanafiConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Hanafi Asr'**
  String get madhabHanafiConfirmTitle;

  /// No description provided for @madhabHanafiConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'In the Hanafi school, the Asr (afternoon) time begins about an hour later than in the other schools. Most official timetables — including Diyanet — use the standard (Non-Hanafi) Asr, so with Hanafi your Asr will look later than those calendars. Do you still want to use the Hanafi Asr?'**
  String get madhabHanafiConfirmBody;

  /// No description provided for @madhabHanafiConfirmAccept.
  ///
  /// In en, this message translates to:
  /// **'Use Hanafi'**
  String get madhabHanafiConfirmAccept;

  /// No description provided for @highLatitudeRule.
  ///
  /// In en, this message translates to:
  /// **'High-Latitude Rule'**
  String get highLatitudeRule;

  /// No description provided for @highLatitudeRuleNote.
  ///
  /// In en, this message translates to:
  /// **'Only affects Fajr and Isha in summer at far-northern latitudes (e.g. northern Europe), where true twilight may not occur. Leave on Automatic unless your local mosque differs.'**
  String get highLatitudeRuleNote;

  /// No description provided for @hlrAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (recommended)'**
  String get hlrAuto;

  /// No description provided for @hlrAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Best rule for your method'**
  String get hlrAutoHint;

  /// No description provided for @hlrAngle.
  ///
  /// In en, this message translates to:
  /// **'Angle-based'**
  String get hlrAngle;

  /// No description provided for @hlrAngleHint.
  ///
  /// In en, this message translates to:
  /// **'Proportional to the short night'**
  String get hlrAngleHint;

  /// No description provided for @hlrSeventh.
  ///
  /// In en, this message translates to:
  /// **'One-seventh of night'**
  String get hlrSeventh;

  /// No description provided for @hlrSeventhHint.
  ///
  /// In en, this message translates to:
  /// **'Fixed 1/7 of the night'**
  String get hlrSeventhHint;

  /// No description provided for @hlrMidnight.
  ///
  /// In en, this message translates to:
  /// **'Middle of night'**
  String get hlrMidnight;

  /// No description provided for @hlrMidnightHint.
  ///
  /// In en, this message translates to:
  /// **'Midpoint between sunset and sunrise'**
  String get hlrMidnightHint;

  /// No description provided for @hlrNearestDay.
  ///
  /// In en, this message translates to:
  /// **'Diyanet'**
  String get hlrNearestDay;

  /// No description provided for @hlrNearestDayHint.
  ///
  /// In en, this message translates to:
  /// **'Diyanet high-latitude estimate'**
  String get hlrNearestDayHint;

  /// No description provided for @timeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time Format'**
  String get timeFormat;

  /// No description provided for @tfSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic (device)'**
  String get tfSystem;

  /// No description provided for @tfH12.
  ///
  /// In en, this message translates to:
  /// **'12-hour (AM/PM)'**
  String get tfH12;

  /// No description provided for @tfH24.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get tfH24;

  /// No description provided for @advancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advancedSettings;

  /// No description provided for @fineTuneTitle.
  ///
  /// In en, this message translates to:
  /// **'Fine-tune times (min)'**
  String get fineTuneTitle;

  /// No description provided for @fineTuneNote.
  ///
  /// In en, this message translates to:
  /// **'Shift any prayer by a few minutes to match your local mosque or calendar.'**
  String get fineTuneNote;

  /// No description provided for @scrollForAllTimes.
  ///
  /// In en, this message translates to:
  /// **'All prayer times below'**
  String get scrollForAllTimes;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @calculation.
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get calculation;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @adhanAudio.
  ///
  /// In en, this message translates to:
  /// **'Adhan Audio'**
  String get adhanAudio;

  /// No description provided for @supportAndTrust.
  ///
  /// In en, this message translates to:
  /// **'Support & Trust'**
  String get supportAndTrust;

  /// No description provided for @permissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Permission Needed'**
  String get permissionNeeded;

  /// No description provided for @pleaseAllowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Please allow notifications in iPhone Settings.'**
  String get pleaseAllowNotifications;

  /// No description provided for @fullAdhanOnNotificationTap.
  ///
  /// In en, this message translates to:
  /// **'Full adhan on notification tap'**
  String get fullAdhanOnNotificationTap;

  /// No description provided for @playDuaAfterAdhan.
  ///
  /// In en, this message translates to:
  /// **'Play dua after adhan'**
  String get playDuaAfterAdhan;

  /// No description provided for @lockScreenTimeline.
  ///
  /// In en, this message translates to:
  /// **'Lock screen prayer timeline'**
  String get lockScreenTimeline;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewLockScreenTimelineBody.
  ///
  /// In en, this message translates to:
  /// **'Lock screen prayer timeline: see your prayer day at a glance on the lock screen and Dynamic Island. You can turn it off anytime in Settings → Lock screen prayer timeline.'**
  String get whatsNewLockScreenTimelineBody;

  /// No description provided for @whatsNewLockStepTitle.
  ///
  /// In en, this message translates to:
  /// **'On your lock screen'**
  String get whatsNewLockStepTitle;

  /// No description provided for @whatsNewLockStepBody.
  ///
  /// In en, this message translates to:
  /// **'Your prayer day at a glance — current prayer, timeline, and a live countdown to the next one. Updates while your phone stays locked.'**
  String get whatsNewLockStepBody;

  /// No description provided for @whatsNewSettingsStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn it off anytime'**
  String get whatsNewSettingsStepTitle;

  /// No description provided for @whatsNewSettingsStepBody.
  ///
  /// In en, this message translates to:
  /// **'Open Settings and toggle off ‘Lock screen prayer timeline’ if you don\'t want the activity on your lock screen.'**
  String get whatsNewSettingsStepBody;

  /// No description provided for @whatsNewNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get whatsNewNext;

  /// No description provided for @whatsNewGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get whatsNewGotIt;

  /// No description provided for @adhanPackLabel.
  ///
  /// In en, this message translates to:
  /// **'Adhan Pack: {packName}'**
  String adhanPackLabel(String packName);

  /// No description provided for @adhanPacks.
  ///
  /// In en, this message translates to:
  /// **'Adhan Packs'**
  String get adhanPacks;

  /// No description provided for @downloadAdhanPack.
  ///
  /// In en, this message translates to:
  /// **'Download Adhan Pack'**
  String get downloadAdhanPack;

  /// No description provided for @adhanPackDownloadPrompt.
  ///
  /// In en, this message translates to:
  /// **'{packName} will be downloaded to your device. Continue?'**
  String adhanPackDownloadPrompt(String packName);

  /// No description provided for @downloadingAdhanPack.
  ///
  /// In en, this message translates to:
  /// **'Downloading adhan pack...'**
  String get downloadingAdhanPack;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String downloadFailed(String error);

  /// No description provided for @packDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{packName} downloaded.'**
  String packDownloaded(String packName);

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// No description provided for @sendFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open a quick form'**
  String get sendFeedbackSubtitle;

  /// No description provided for @widgetSetup.
  ///
  /// In en, this message translates to:
  /// **'Widget Setup'**
  String get widgetSetup;

  /// No description provided for @widgetSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How to add and refresh the live home screen widget.'**
  String get widgetSetupSubtitle;

  /// No description provided for @privacyNotes.
  ///
  /// In en, this message translates to:
  /// **'Privacy Notes'**
  String get privacyNotes;

  /// No description provided for @privacyNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read how data is handled on-device.'**
  String get privacyNotesSubtitle;

  /// No description provided for @qurbTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Qurb: Dhikr & Tasbih'**
  String get qurbTileTitle;

  /// No description provided for @qurbTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Our other app for dhikr and tasbih counting'**
  String get qurbTileSubtitle;

  /// No description provided for @thankYouForUsing.
  ///
  /// In en, this message translates to:
  /// **'Thank you for using Digital Minaret.'**
  String get thankYouForUsing;

  /// No description provided for @appAlwaysFree.
  ///
  /// In en, this message translates to:
  /// **'This app will always stay ad-free and free to use.'**
  String get appAlwaysFree;

  /// No description provided for @rateDigitalMinaret.
  ///
  /// In en, this message translates to:
  /// **'Rate Digital Minaret'**
  String get rateDigitalMinaret;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link on this device.'**
  String get couldNotOpenLink;

  /// No description provided for @couldNotPlayPreview.
  ///
  /// In en, this message translates to:
  /// **'Could not play adhan preview: {error}'**
  String couldNotPlayPreview(String error);

  /// No description provided for @notificationsCouldNotBeScheduled.
  ///
  /// In en, this message translates to:
  /// **'Notifications could not be fully scheduled: {error}'**
  String notificationsCouldNotBeScheduled(String error);

  /// No description provided for @couldNotContinue.
  ///
  /// In en, this message translates to:
  /// **'Could not continue. Please try again. ({error})'**
  String couldNotContinue(String error);

  /// No description provided for @hadithOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Hadith of the Day'**
  String get hadithOfTheDay;

  /// No description provided for @ramadanDua.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Dua'**
  String get ramadanDua;

  /// No description provided for @verseFromQuran.
  ///
  /// In en, this message translates to:
  /// **'Verse from the Quran'**
  String get verseFromQuran;

  /// No description provided for @hadithBody.
  ///
  /// In en, this message translates to:
  /// **'The month of Ramadan has come to you, a blessed month which Allah has obligated you to fast. (Nasa\'i)'**
  String get hadithBody;

  /// No description provided for @duaBody.
  ///
  /// In en, this message translates to:
  /// **'O Allah, I ask You for Your love, and the love of those who love You, and the deeds that bring me closer to Your love.'**
  String get duaBody;

  /// No description provided for @verseBody.
  ///
  /// In en, this message translates to:
  /// **'O you who have believed, decreed upon you is fasting as it was decreed upon those before you that you may become righteous. (Al-Baqarah 2:183)'**
  String get verseBody;

  /// No description provided for @purchaseDidNotComplete.
  ///
  /// In en, this message translates to:
  /// **'Purchase did not complete.'**
  String get purchaseDidNotComplete;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank You'**
  String get thankYou;

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Feedback for Digital Minaret'**
  String get feedbackSubject;

  /// No description provided for @mailCouldNotBeOpened.
  ///
  /// In en, this message translates to:
  /// **'Mail app could not be opened.'**
  String get mailCouldNotBeOpened;

  /// No description provided for @openMailApp.
  ///
  /// In en, this message translates to:
  /// **'Open Mail App'**
  String get openMailApp;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @yourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get yourFeedback;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'This opens your default mail app with prefilled fields.'**
  String get feedbackHint;

  /// No description provided for @privacyNoAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'No account required'**
  String get privacyNoAccountRequired;

  /// No description provided for @privacyNoAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You can use the app without creating an account or sharing personal profile data.'**
  String get privacyNoAccountBody;

  /// No description provided for @privacyLocationOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Location stays on device'**
  String get privacyLocationOnDevice;

  /// No description provided for @privacyLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Location is used only to calculate prayer times and is stored locally on your phone.'**
  String get privacyLocationBody;

  /// No description provided for @privacyNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads, no trackers'**
  String get privacyNoAds;

  /// No description provided for @privacyNoAdsBody.
  ///
  /// In en, this message translates to:
  /// **'The app has no advertising SDK and no analytics tracking by default.'**
  String get privacyNoAdsBody;

  /// No description provided for @privacyNotificationsLocal.
  ///
  /// In en, this message translates to:
  /// **'Notifications are local'**
  String get privacyNotificationsLocal;

  /// No description provided for @privacyNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer notifications are scheduled and triggered directly on device.'**
  String get privacyNotificationsBody;

  /// No description provided for @privacyFeedbackOptIn.
  ///
  /// In en, this message translates to:
  /// **'Feedback is opt-in'**
  String get privacyFeedbackOptIn;

  /// No description provided for @privacyFeedbackBody.
  ///
  /// In en, this message translates to:
  /// **'If you tap feedback, your default mail app opens. Nothing is sent automatically.'**
  String get privacyFeedbackBody;

  /// No description provided for @widgetSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Widget Setup'**
  String get widgetSetupTitle;

  /// No description provided for @widgetLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Widget'**
  String get widgetLiveTitle;

  /// No description provided for @widgetLiveBody.
  ///
  /// In en, this message translates to:
  /// **'The widget shows current prayer, next prayer and remaining time. Data updates when app calculates/syncs prayer times, and timeline refreshes each minute.'**
  String get widgetLiveBody;

  /// No description provided for @widgetIosTitle.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get widgetIosTitle;

  /// No description provided for @widgetIosBody.
  ///
  /// In en, this message translates to:
  /// **'Long press Home Screen > + > Digital Minaret > choose size > Add Widget.\nIf it does not appear after an update: remove widget, open app once, then add again.'**
  String get widgetIosBody;

  /// No description provided for @widgetAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get widgetAndroidTitle;

  /// No description provided for @widgetAndroidBody.
  ///
  /// In en, this message translates to:
  /// **'Long press Home Screen > Widgets > Digital Minaret.\nIf stale: remove/re-add widget and open app once to push fresh times.'**
  String get widgetAndroidBody;

  /// No description provided for @widgetTypographyTitle.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get widgetTypographyTitle;

  /// No description provided for @widgetTypographyBody.
  ///
  /// In en, this message translates to:
  /// **'Widget typography is aligned with app style (Cinzel + Manrope) on both iOS and Android.'**
  String get widgetTypographyBody;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @hijriMuharram.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMuharram;

  /// No description provided for @hijriSafar.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriSafar;

  /// No description provided for @hijriRabiAwwal.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Awwal'**
  String get hijriRabiAwwal;

  /// No description provided for @hijriRabiThani.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Thani'**
  String get hijriRabiThani;

  /// No description provided for @hijriJumadaAwwal.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Awwal'**
  String get hijriJumadaAwwal;

  /// No description provided for @hijriJumadaThani.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Thani'**
  String get hijriJumadaThani;

  /// No description provided for @hijriRajab.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriRajab;

  /// No description provided for @hijriShaaban.
  ///
  /// In en, this message translates to:
  /// **'Shaaban'**
  String get hijriShaaban;

  /// No description provided for @hijriRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get hijriRamadan;

  /// No description provided for @hijriShawwal.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriShawwal;

  /// No description provided for @hijriDhuAlQadah.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qadah'**
  String get hijriDhuAlQadah;

  /// No description provided for @hijriDhuAlHijjah.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriDhuAlHijjah;

  /// No description provided for @hijriDateFormat.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year} AH'**
  String hijriDateFormat(String day, String month, String year);

  /// No description provided for @eidAlFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr Prayer'**
  String get eidAlFitr;

  /// No description provided for @eidAlAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha Prayer'**
  String get eidAlAdha;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @towardsTheQibla.
  ///
  /// In en, this message translates to:
  /// **'TOWARDS THE QIBLA'**
  String get towardsTheQibla;

  /// No description provided for @compassNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Compass sensor not available on this device.'**
  String get compassNotAvailable;

  /// No description provided for @locationRequiredForQibla.
  ///
  /// In en, this message translates to:
  /// **'Location is required to determine Qibla direction.'**
  String get locationRequiredForQibla;

  /// No description provided for @paTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Alarm'**
  String get paTitle;

  /// No description provided for @paHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How does the alarm work?'**
  String get paHowItWorks;

  /// No description provided for @paTahajjudAlarm.
  ///
  /// In en, this message translates to:
  /// **'Tahajjud Alarm'**
  String get paTahajjudAlarm;

  /// No description provided for @paSabahAlarm.
  ///
  /// In en, this message translates to:
  /// **'Morning Alarm'**
  String get paSabahAlarm;

  /// No description provided for @paPresetLastThird.
  ///
  /// In en, this message translates to:
  /// **'Last third of the night'**
  String get paPresetLastThird;

  /// No description provided for @paPresetLastThirdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended wake time'**
  String get paPresetLastThirdSubtitle;

  /// No description provided for @paPresetLastSixth.
  ///
  /// In en, this message translates to:
  /// **'Last sixth of the night'**
  String get paPresetLastSixth;

  /// No description provided for @paPresetLastSixthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Short tahajjud / latest wake'**
  String get paPresetLastSixthSubtitle;

  /// No description provided for @paBadgeMostVirtuous.
  ///
  /// In en, this message translates to:
  /// **'MOST VIRTUOUS TIME'**
  String get paBadgeMostVirtuous;

  /// No description provided for @paCustomTime.
  ///
  /// In en, this message translates to:
  /// **'Custom time'**
  String get paCustomTime;

  /// No description provided for @paRangeBetween.
  ///
  /// In en, this message translates to:
  /// **'Between {start} and {end}'**
  String paRangeBetween(String start, String end);

  /// No description provided for @paSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get paSelect;

  /// No description provided for @paSabahWindowInfo.
  ///
  /// In en, this message translates to:
  /// **'Sunrise {shuruq} · latest {latest}'**
  String paSabahWindowInfo(String shuruq, String latest);

  /// No description provided for @paMinutesBeforeSunrise.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before sunrise'**
  String paMinutesBeforeSunrise(int minutes);

  /// No description provided for @paMinutesBeforeFajr.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before Fajr'**
  String paMinutesBeforeFajr(int minutes);

  /// No description provided for @paTahajjudFajrInfo.
  ///
  /// In en, this message translates to:
  /// **'Fajr {fajr}'**
  String paTahajjudFajrInfo(String fajr);

  /// No description provided for @paSaved.
  ///
  /// In en, this message translates to:
  /// **'Your alarm settings are saved.'**
  String get paSaved;

  /// No description provided for @paSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get paSave;

  /// No description provided for @paClampedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your time was adjusted to the allowed range: {time}'**
  String paClampedNotice(String time);

  /// No description provided for @paTooShortTahajjud.
  ///
  /// In en, this message translates to:
  /// **'This night is too short to set a custom Tahajjud time.'**
  String get paTooShortTahajjud;

  /// No description provided for @paTooShortSabah.
  ///
  /// In en, this message translates to:
  /// **'The gap between Fajr and sunrise is too short for a custom time.'**
  String get paTooShortSabah;

  /// No description provided for @paNeedLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your location first, then you can set an alarm.'**
  String get paNeedLocation;

  /// No description provided for @paGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Alarm Guide'**
  String get paGuideTitle;

  /// No description provided for @paGuideIntro.
  ///
  /// In en, this message translates to:
  /// **'The night runs from the evening adhan to the dawn adhan and is divided into parts. The alarm wakes you in the right part.'**
  String get paGuideIntro;

  /// No description provided for @paNightJourney.
  ///
  /// In en, this message translates to:
  /// **'The Night\'s Journey'**
  String get paNightJourney;

  /// No description provided for @paMarkerEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get paMarkerEvening;

  /// No description provided for @paMarkerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get paMarkerFajr;

  /// No description provided for @paGuideAlarmTeaser.
  ///
  /// In en, this message translates to:
  /// **'Snooze, the walking task, emergency alert and the Fajr handover'**
  String get paGuideAlarmTeaser;

  /// No description provided for @paAlarmBlock1Heading.
  ///
  /// In en, this message translates to:
  /// **'Dismiss by walking'**
  String get paAlarmBlock1Heading;

  /// No description provided for @paAlarmBlock1Body.
  ///
  /// In en, this message translates to:
  /// **'To stop the alarm you must actually get up and take a few steps. A single shake or unlocking the screen is not enough. This module only confirms that you got up; it does not detect prayer.'**
  String get paAlarmBlock1Body;

  /// No description provided for @paAlarmBlock2Heading.
  ///
  /// In en, this message translates to:
  /// **'Smart snooze'**
  String get paAlarmBlock2Heading;

  /// No description provided for @paAlarmBlock2Body.
  ///
  /// In en, this message translates to:
  /// **'As time runs short the snooze interval shortens; after three snoozes it rings only at one-minute intervals. In the last 10 minutes snooze is disabled entirely.'**
  String get paAlarmBlock2Body;

  /// No description provided for @paAlarmBlock3Heading.
  ///
  /// In en, this message translates to:
  /// **'Emergency alert'**
  String get paAlarmBlock3Heading;

  /// No description provided for @paAlarmBlock3Body.
  ///
  /// In en, this message translates to:
  /// **'When the final minutes arrive and you are still in bed, the alarm escalates to its highest level and warns you in a way you cannot miss.'**
  String get paAlarmBlock3Body;

  /// No description provided for @paAlarmBlock4Heading.
  ///
  /// In en, this message translates to:
  /// **'Fajr handover'**
  String get paAlarmBlock4Heading;

  /// No description provided for @paAlarmBlock4Body.
  ///
  /// In en, this message translates to:
  /// **'When Fajr begins the Tahajjud cycle closes and control passes to the morning alarm.'**
  String get paAlarmBlock4Body;

  /// No description provided for @paRingTahajjudHeadline.
  ///
  /// In en, this message translates to:
  /// **'Tahajjud time'**
  String get paRingTahajjudHeadline;

  /// No description provided for @paRingSabahHeadline.
  ///
  /// In en, this message translates to:
  /// **'Morning prayer'**
  String get paRingSabahHeadline;

  /// No description provided for @paRingTimeToFajr.
  ///
  /// In en, this message translates to:
  /// **'Time to Fajr: {time}'**
  String paRingTimeToFajr(String time);

  /// No description provided for @paRingTimeToSunrise.
  ///
  /// In en, this message translates to:
  /// **'Time to sunrise: {time}'**
  String paRingTimeToSunrise(String time);

  /// No description provided for @paRingEmergency.
  ///
  /// In en, this message translates to:
  /// **'URGENT: time is running out and you are still in bed!'**
  String get paRingEmergency;

  /// No description provided for @paRingWalkToStop.
  ///
  /// In en, this message translates to:
  /// **'Walk to dismiss the alarm'**
  String get paRingWalkToStop;

  /// No description provided for @paRingStepCount.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} steps'**
  String paRingStepCount(int current, int total);

  /// No description provided for @paRingNotShake.
  ///
  /// In en, this message translates to:
  /// **'A single shake or unlocking the screen is not enough.'**
  String get paRingNotShake;

  /// No description provided for @paRingSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get paRingSnooze;

  /// No description provided for @paRingSnoozeShort.
  ///
  /// In en, this message translates to:
  /// **'Snooze (1 min)'**
  String get paRingSnoozeShort;

  /// No description provided for @paRingSnoozeOff.
  ///
  /// In en, this message translates to:
  /// **'Snooze off'**
  String get paRingSnoozeOff;

  /// No description provided for @paRingSnoozeDenied.
  ///
  /// In en, this message translates to:
  /// **'Time is short — snooze is off. Please get up and walk.'**
  String get paRingSnoozeDenied;

  /// No description provided for @paNotifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Tahajjud and morning prayer alarms'**
  String get paNotifChannelDesc;

  /// No description provided for @paNotifTahajjudBody.
  ///
  /// In en, this message translates to:
  /// **'Get up — there is time for the night prayer. Walk to dismiss.'**
  String get paNotifTahajjudBody;

  /// No description provided for @paNotifSabahBody.
  ///
  /// In en, this message translates to:
  /// **'Sunrise is near. Get up for the morning prayer; walk to dismiss.'**
  String get paNotifSabahBody;

  /// No description provided for @paMissedTahajjud.
  ///
  /// In en, this message translates to:
  /// **'You missed Tahajjud — you are up for Fajr.'**
  String get paMissedTahajjud;

  /// No description provided for @paSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An alarm that gets you out of bed for Tahajjud and Fajr'**
  String get paSettingsSubtitle;

  /// No description provided for @paSettingsHowItWorksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Night division, the walking task and the Fajr handover'**
  String get paSettingsHowItWorksSubtitle;

  /// No description provided for @paRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get paRepeat;

  /// No description provided for @paEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get paEveryDay;

  /// No description provided for @paRequireWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk to dismiss'**
  String get paRequireWalk;

  /// No description provided for @paRequireWalkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get out of bed by walking a few steps'**
  String get paRequireWalkSubtitle;

  /// No description provided for @paRingDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get paRingDismiss;

  /// No description provided for @paDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Test the alarm'**
  String get paDemoTitle;

  /// No description provided for @paDemoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule a one-off alarm to check it works on this device'**
  String get paDemoSubtitle;

  /// No description provided for @paDemoIn10s.
  ///
  /// In en, this message translates to:
  /// **'In 10s'**
  String get paDemoIn10s;

  /// No description provided for @paDemoIn1m.
  ///
  /// In en, this message translates to:
  /// **'In 1 min'**
  String get paDemoIn1m;

  /// No description provided for @paDemoScheduled.
  ///
  /// In en, this message translates to:
  /// **'Test alarm set. Lock your screen — it will ring shortly.'**
  String get paDemoScheduled;

  /// No description provided for @paAlarmSound.
  ///
  /// In en, this message translates to:
  /// **'Alarm sound'**
  String get paAlarmSound;

  /// No description provided for @paSoundClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get paSoundClassic;

  /// No description provided for @paSoundChime.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get paSoundChime;

  /// No description provided for @paSoundPulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get paSoundPulse;

  /// No description provided for @paSoundMarimba.
  ///
  /// In en, this message translates to:
  /// **'Marimba'**
  String get paSoundMarimba;

  /// No description provided for @paSoundDigital.
  ///
  /// In en, this message translates to:
  /// **'Digital'**
  String get paSoundDigital;

  /// No description provided for @paSoundKalimba.
  ///
  /// In en, this message translates to:
  /// **'Kalimba'**
  String get paSoundKalimba;

  /// No description provided for @paSoundHarp.
  ///
  /// In en, this message translates to:
  /// **'Harp'**
  String get paSoundHarp;

  /// No description provided for @paSoundBirdsong.
  ///
  /// In en, this message translates to:
  /// **'Birdsong'**
  String get paSoundBirdsong;

  /// No description provided for @paSoundGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle rise'**
  String get paSoundGentle;

  /// No description provided for @paSoundRipple.
  ///
  /// In en, this message translates to:
  /// **'Ripple'**
  String get paSoundRipple;

  /// No description provided for @paSoundLoud.
  ///
  /// In en, this message translates to:
  /// **'Loud'**
  String get paSoundLoud;

  /// No description provided for @paGaitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Steps can\'t be detected — dismiss manually'**
  String get paGaitUnavailable;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @premiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Support the app — all features stay free for everyone.'**
  String get premiumSubtitle;

  /// No description provided for @premiumExplanation.
  ///
  /// In en, this message translates to:
  /// **'Digital Minaret is completely free: no ads, no locked features — and it will stay that way. Premium does not unlock anything. Your subscription helps cover server, maintenance and development costs, and you receive a Supporter badge as a thank you.'**
  String get premiumExplanation;

  /// No description provided for @premiumPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price} / year'**
  String premiumPerYear(String price);

  /// No description provided for @premiumJoin.
  ///
  /// In en, this message translates to:
  /// **'Join Premium'**
  String get premiumJoin;

  /// No description provided for @premiumActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'You are a Supporter'**
  String get premiumActiveTitle;

  /// No description provided for @premiumActiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for supporting Digital Minaret. Your contribution helps cover server and development costs and keeps the app free for everyone.'**
  String get premiumActiveMessage;

  /// No description provided for @supporterBadge.
  ///
  /// In en, this message translates to:
  /// **'Supporter'**
  String get supporterBadge;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchases;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Your purchases have been restored.'**
  String get restoreDone;

  /// No description provided for @restoreNone.
  ///
  /// In en, this message translates to:
  /// **'No previous purchase was found.'**
  String get restoreNone;

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage Subscription'**
  String get manageSubscription;

  /// No description provided for @premiumUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Premium is currently unavailable. Please try again later.'**
  String get premiumUnavailable;

  /// No description provided for @premiumLegal.
  ///
  /// In en, this message translates to:
  /// **'Renews yearly. You can cancel anytime from your store account settings.'**
  String get premiumLegal;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use (EULA)'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @rateCardBody.
  ///
  /// In en, this message translates to:
  /// **'Digital Minaret is ad-free and free. A few words from you on the Store help someone else find it.'**
  String get rateCardBody;

  /// No description provided for @rateCardButton.
  ///
  /// In en, this message translates to:
  /// **'Leave a Review'**
  String get rateCardButton;

  /// No description provided for @premiumPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Digital Minaret is, and will always be, completely free — Premium doesn\'t unlock anything new. If you\'d like to help cover the servers, maintenance, and continued development of apps like this one, becoming a Premium supporter is a small, optional way to do that. No pressure at all — thank you for using the app either way.'**
  String get premiumPromptBody;

  /// No description provided for @premiumPromptCta.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get premiumPromptCta;

  /// No description provided for @paPrayerTimesAlarm.
  ///
  /// In en, this message translates to:
  /// **'Prayer time alarms'**
  String get paPrayerTimesAlarm;

  /// No description provided for @paPrayerTimesAlarmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional: a plain alarm at the prayers you pick. No walking needed.'**
  String get paPrayerTimesAlarmSubtitle;

  /// No description provided for @paPrayerAlarmLead.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get paPrayerAlarmLead;

  /// No description provided for @paPrayerAlarmOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get paPrayerAlarmOnTime;

  /// No description provided for @paPrayerAlarmMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String paPrayerAlarmMinutesBefore(int minutes);

  /// No description provided for @paPrayerAlarmNow.
  ///
  /// In en, this message translates to:
  /// **'Time for {prayer}'**
  String paPrayerAlarmNow(String prayer);

  /// No description provided for @paPrayerAlarmSoon.
  ///
  /// In en, this message translates to:
  /// **'{prayer} in {minutes} min'**
  String paPrayerAlarmSoon(String prayer, int minutes);

  /// No description provided for @paAlarmKitDenied.
  ///
  /// In en, this message translates to:
  /// **'Saved. To ring in Silent mode, allow Alarms for Digital Minaret in Settings.'**
  String get paAlarmKitDenied;

  /// No description provided for @paEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get paEdit;

  /// No description provided for @paAutoSave.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved automatically'**
  String get paAutoSave;

  /// No description provided for @paNoPrayersPicked.
  ///
  /// In en, this message translates to:
  /// **'No prayers picked'**
  String get paNoPrayersPicked;

  /// No description provided for @paRingDhikrToStop.
  ///
  /// In en, this message translates to:
  /// **'Count dhikr to stop'**
  String get paRingDhikrToStop;

  /// No description provided for @paDhikrTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the screen each time you say it'**
  String get paDhikrTapHint;

  /// No description provided for @paDhikrPace.
  ///
  /// In en, this message translates to:
  /// **'No rushing · at most {count} every 10 seconds'**
  String paDhikrPace(int count);

  /// No description provided for @paDhikrTooFast.
  ///
  /// In en, this message translates to:
  /// **'Too fast, so the count was reset. Say the dhikr with each tap.'**
  String get paDhikrTooFast;

  /// No description provided for @paDhikrDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept it'**
  String get paDhikrDoneTitle;

  /// No description provided for @paDhikrDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The alarm is off. Have a blessed prayer.'**
  String get paDhikrDoneBody;

  /// No description provided for @paDhikrQurbTitle.
  ///
  /// In en, this message translates to:
  /// **'This counter comes from Qurb'**
  String get paDhikrQurbTitle;

  /// No description provided for @paDhikrQurbBody.
  ///
  /// In en, this message translates to:
  /// **'Try Qurb for your daily dhikr and goals.'**
  String get paDhikrQurbBody;

  /// No description provided for @paDhikrQurbButton.
  ///
  /// In en, this message translates to:
  /// **'Get'**
  String get paDhikrQurbButton;

  /// No description provided for @paDhikrClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get paDhikrClose;

  /// No description provided for @paMissionTitle.
  ///
  /// In en, this message translates to:
  /// **'How should it stop?'**
  String get paMissionTitle;

  /// No description provided for @paMissionNone.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get paMissionNone;

  /// No description provided for @paMissionNoneSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop, snooze on'**
  String get paMissionNoneSub;

  /// No description provided for @paMissionWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get paMissionWalk;

  /// No description provided for @paMissionDhikr.
  ///
  /// In en, this message translates to:
  /// **'Dhikr'**
  String get paMissionDhikr;

  /// No description provided for @paMissionDhikrSub.
  ///
  /// In en, this message translates to:
  /// **'Count a random dhikr each time (33–129)'**
  String get paMissionDhikrSub;

  /// No description provided for @paMissionSink.
  ///
  /// In en, this message translates to:
  /// **'Sink'**
  String get paMissionSink;

  /// No description provided for @paMissionSinkSub.
  ///
  /// In en, this message translates to:
  /// **'A photo of your sink with the water running'**
  String get paMissionSinkSub;

  /// No description provided for @paMissionSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get paMissionSoon;

  /// No description provided for @paDhikrMeaning1.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah and praise be to Him; glory be to Allah, the Most Great.'**
  String get paDhikrMeaning1;

  /// No description provided for @paDhikrMeaning2.
  ///
  /// In en, this message translates to:
  /// **'There is no god but You, glory be to You; truly I have been among the wrongdoers. (Al-Anbiya 87)'**
  String get paDhikrMeaning2;

  /// No description provided for @paDhikrMeaning3.
  ///
  /// In en, this message translates to:
  /// **'There is no god but Allah.'**
  String get paDhikrMeaning3;

  /// No description provided for @paDhikrMeaning4.
  ///
  /// In en, this message translates to:
  /// **'O Allah, send blessings upon our master Muhammad.'**
  String get paDhikrMeaning4;

  /// No description provided for @paDhikrMeaning5.
  ///
  /// In en, this message translates to:
  /// **'I seek Allah\'s forgiveness.'**
  String get paDhikrMeaning5;

  /// No description provided for @paDhikrMeaning6.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah, free of every imperfection.'**
  String get paDhikrMeaning6;

  /// No description provided for @paDhikrMeaning7.
  ///
  /// In en, this message translates to:
  /// **'All praise belongs to Allah.'**
  String get paDhikrMeaning7;

  /// No description provided for @paDhikrMeaning8.
  ///
  /// In en, this message translates to:
  /// **'Allah is the Greatest.'**
  String get paDhikrMeaning8;

  /// No description provided for @paDhikrMeaning9.
  ///
  /// In en, this message translates to:
  /// **'O Allah, the Most Subtle and Kind.'**
  String get paDhikrMeaning9;

  /// No description provided for @paDhikrMeaning10.
  ///
  /// In en, this message translates to:
  /// **'Prayer is better than sleep.'**
  String get paDhikrMeaning10;

  /// No description provided for @paSuggestCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a way to wake up for prayer?'**
  String get paSuggestCardTitle;

  /// No description provided for @paSuggestCardBody.
  ///
  /// In en, this message translates to:
  /// **'Suggest it. The best ideas may become new ways to stop the alarm.'**
  String get paSuggestCardBody;

  /// No description provided for @paSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest a method'**
  String get paSuggestTitle;

  /// No description provided for @paSuggestIntro.
  ///
  /// In en, this message translates to:
  /// **'What helps you get up for prayer? Share it with us. Ideas that work for many people may become new ways to stop the alarm.'**
  String get paSuggestIntro;

  /// No description provided for @paSuggestKindLabel.
  ///
  /// In en, this message translates to:
  /// **'What kind of method?'**
  String get paSuggestKindLabel;

  /// No description provided for @paSuggestKindTask.
  ///
  /// In en, this message translates to:
  /// **'A task'**
  String get paSuggestKindTask;

  /// No description provided for @paSuggestKindSound.
  ///
  /// In en, this message translates to:
  /// **'A sound'**
  String get paSuggestKindSound;

  /// No description provided for @paSuggestKindHabit.
  ///
  /// In en, this message translates to:
  /// **'A habit'**
  String get paSuggestKindHabit;

  /// No description provided for @paSuggestKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paSuggestKindOther;

  /// No description provided for @paSuggestMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Your method in one line'**
  String get paSuggestMethodLabel;

  /// No description provided for @paSuggestMethodHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Make wudu before stopping the alarm'**
  String get paSuggestMethodHint;

  /// No description provided for @paSuggestDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'How does it work? (optional)'**
  String get paSuggestDetailsLabel;

  /// No description provided for @paSuggestNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get paSuggestNameLabel;

  /// No description provided for @paSuggestSend.
  ///
  /// In en, this message translates to:
  /// **'Open mail to send'**
  String get paSuggestSend;

  /// No description provided for @paSuggestNote.
  ///
  /// In en, this message translates to:
  /// **'Your mail app opens with everything filled in; just tap Send.'**
  String get paSuggestNote;

  /// No description provided for @paRingSinkToStop.
  ///
  /// In en, this message translates to:
  /// **'Go to the sink to stop'**
  String get paRingSinkToStop;

  /// No description provided for @paSinkSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Your sink'**
  String get paSinkSetupTitle;

  /// No description provided for @paSinkSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Take 3 photos of the sink where you make wudu. When the alarm rings, you\'ll photograph it again and let the water run.'**
  String get paSinkSetupIntro;

  /// No description provided for @paSinkShot1.
  ///
  /// In en, this message translates to:
  /// **'Light on, from the front'**
  String get paSinkShot1;

  /// No description provided for @paSinkShot2.
  ///
  /// In en, this message translates to:
  /// **'One step to the side'**
  String get paSinkShot2;

  /// No description provided for @paSinkShot3.
  ///
  /// In en, this message translates to:
  /// **'Dim light, as at night'**
  String get paSinkShot3;

  /// No description provided for @paSinkTapToShoot.
  ///
  /// In en, this message translates to:
  /// **'Tap to take'**
  String get paSinkTapToShoot;

  /// No description provided for @paSinkPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Keep the faucet and basin in view. The photos never leave your phone.'**
  String get paSinkPrivacy;

  /// No description provided for @paSinkSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get paSinkSave;

  /// No description provided for @paSinkChange.
  ///
  /// In en, this message translates to:
  /// **'Sink photos · Change'**
  String get paSinkChange;

  /// No description provided for @paSinkTryTitle.
  ///
  /// In en, this message translates to:
  /// **'Try it before the alarm'**
  String get paSinkTryTitle;

  /// No description provided for @paSinkTryPhoto.
  ///
  /// In en, this message translates to:
  /// **'Try a photo'**
  String get paSinkTryPhoto;

  /// No description provided for @paSinkTryWater.
  ///
  /// In en, this message translates to:
  /// **'Try the water'**
  String get paSinkTryWater;

  /// No description provided for @paSinkTryMatch.
  ///
  /// In en, this message translates to:
  /// **'That\'s your sink'**
  String get paSinkTryMatch;

  /// No description provided for @paSinkTryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like your sink'**
  String get paSinkTryNoMatch;

  /// No description provided for @paSinkScore.
  ///
  /// In en, this message translates to:
  /// **'Difference {score} · limit {limit}'**
  String paSinkScore(String score, String limit);

  /// No description provided for @paSinkWaterLevel.
  ///
  /// In en, this message translates to:
  /// **'Water sound: {percent}%'**
  String paSinkWaterLevel(int percent);

  /// No description provided for @paSinkCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Turn it on in Settings › Digital Minaret.'**
  String get paSinkCameraDenied;

  /// No description provided for @paSinkMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is off, so the water can\'t be heard. Turn it on in Settings › Digital Minaret.'**
  String get paSinkMicDenied;

  /// No description provided for @paSinkNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Sink photos are missing, so this alarm stops with a tap.'**
  String get paSinkNotSetUp;

  /// No description provided for @paSinkStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 2'**
  String paSinkStep(int n);

  /// No description provided for @paSinkGoTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to the sink and turn on the water'**
  String get paSinkGoTitle;

  /// No description provided for @paSinkGoBody.
  ///
  /// In en, this message translates to:
  /// **'Then photograph the sink from the angle of your saved photos.'**
  String get paSinkGoBody;

  /// No description provided for @paSinkOpenCamera.
  ///
  /// In en, this message translates to:
  /// **'Open camera'**
  String get paSinkOpenCamera;

  /// No description provided for @paSinkChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get paSinkChecking;

  /// No description provided for @paSinkNoMatch.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t look like your sink. Try again from the angle of your saved photos.'**
  String get paSinkNoMatch;

  /// No description provided for @paSinkSkipPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo not working? Go to the water step'**
  String get paSinkSkipPhoto;

  /// No description provided for @paSinkRecognized.
  ///
  /// In en, this message translates to:
  /// **'Sink recognized'**
  String get paSinkRecognized;

  /// No description provided for @paSinkListening.
  ///
  /// In en, this message translates to:
  /// **'Listening for running water…'**
  String get paSinkListening;

  /// No description provided for @paSinkListeningBody.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone near the faucet. The alarm is quiet while it listens.'**
  String get paSinkListeningBody;

  /// No description provided for @paSinkNoWater.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t hear water. Open the faucet a little more.'**
  String get paSinkNoWater;

  /// No description provided for @paSinkListenAgain.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get paSinkListenAgain;

  /// No description provided for @paSinkDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'The water is running'**
  String get paSinkDoneTitle;

  /// No description provided for @paSinkDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The alarm is off. Make your wudu; the prayer is waiting.'**
  String get paSinkDoneBody;

  /// No description provided for @homeLayout.
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get homeLayout;

  /// No description provided for @homeLayoutPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your home screen'**
  String get homeLayoutPickerTitle;

  /// No description provided for @homeLayoutNextFocus.
  ///
  /// In en, this message translates to:
  /// **'Next prayer first'**
  String get homeLayoutNextFocus;

  /// No description provided for @homeLayoutNextFocusDesc.
  ///
  /// In en, this message translates to:
  /// **'The next prayer is large; the current one sits small above it.'**
  String get homeLayoutNextFocusDesc;

  /// No description provided for @homeLayoutCurrentFocus.
  ///
  /// In en, this message translates to:
  /// **'Current prayer first'**
  String get homeLayoutCurrentFocus;

  /// No description provided for @homeLayoutCurrentFocusDesc.
  ///
  /// In en, this message translates to:
  /// **'The current prayer is large; the next one sits small below it.'**
  String get homeLayoutCurrentFocusDesc;

  /// No description provided for @homeLayoutClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get homeLayoutClassic;

  /// No description provided for @homeLayoutClassicDesc.
  ///
  /// In en, this message translates to:
  /// **'The original look: the current prayer large, the next one in a single line.'**
  String get homeLayoutClassicDesc;

  /// No description provided for @homeLayoutAllTimes.
  ///
  /// In en, this message translates to:
  /// **'All times at once'**
  String get homeLayoutAllTimes;

  /// No description provided for @homeLayoutAllTimesDesc.
  ///
  /// In en, this message translates to:
  /// **'Every prayer time on one screen, no scrolling.'**
  String get homeLayoutAllTimesDesc;

  /// No description provided for @homeLayoutSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get homeLayoutSelected;

  /// No description provided for @homeLayoutUse.
  ///
  /// In en, this message translates to:
  /// **'Use this layout'**
  String get homeLayoutUse;

  /// No description provided for @homeLayoutSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe for more layouts'**
  String get homeLayoutSwipeHint;

  /// No description provided for @homeLayoutDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get homeLayoutDay;

  /// No description provided for @homeLayoutNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get homeLayoutNight;

  /// No description provided for @settingOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingOn;

  /// No description provided for @settingOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingOff;

  /// No description provided for @holyDayThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'The Three Holy Months Begin'**
  String get holyDayThreeMonths;

  /// No description provided for @holyDayRegaib.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Raghaib'**
  String get holyDayRegaib;

  /// No description provided for @holyDayMirac.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Miraj'**
  String get holyDayMirac;

  /// No description provided for @holyDayBerat.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Bara’at'**
  String get holyDayBerat;

  /// No description provided for @holyDayRamadanStart.
  ///
  /// In en, this message translates to:
  /// **'First Day of Ramadan'**
  String get holyDayRamadanStart;

  /// No description provided for @holyDayKadir.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Qadr'**
  String get holyDayKadir;

  /// No description provided for @holyDayEidFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get holyDayEidFitr;

  /// No description provided for @holyDayEidAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get holyDayEidAdha;

  /// No description provided for @holyDayHijriNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get holyDayHijriNewYear;

  /// No description provided for @holyDayAshura.
  ///
  /// In en, this message translates to:
  /// **'Day of Ashura'**
  String get holyDayAshura;

  /// No description provided for @holyDayMevlid.
  ///
  /// In en, this message translates to:
  /// **'Mawlid al-Nabi'**
  String get holyDayMevlid;

  /// No description provided for @holyDayNightOf.
  ///
  /// In en, this message translates to:
  /// **'{date}, evening'**
  String holyDayNightOf(String date);

  /// No description provided for @holyDayGreetKandil.
  ///
  /// In en, this message translates to:
  /// **'A blessed night to you'**
  String get holyDayGreetKandil;

  /// No description provided for @holyDayGreetKadir.
  ///
  /// In en, this message translates to:
  /// **'A blessed Laylat al-Qadr to you'**
  String get holyDayGreetKadir;

  /// No description provided for @holyDayGreetRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Mubarak'**
  String get holyDayGreetRamadan;

  /// No description provided for @holyDayGreetEid.
  ///
  /// In en, this message translates to:
  /// **'Eid Mubarak'**
  String get holyDayGreetEid;

  /// No description provided for @holyDayGreetNewYear.
  ///
  /// In en, this message translates to:
  /// **'A blessed new Hijri year'**
  String get holyDayGreetNewYear;

  /// No description provided for @holyDayGreetAshura.
  ///
  /// In en, this message translates to:
  /// **'A blessed Day of Ashura'**
  String get holyDayGreetAshura;

  /// No description provided for @holyDayGreetThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Blessed three months to you'**
  String get holyDayGreetThreeMonths;

  /// No description provided for @holyDayBodyNight.
  ///
  /// In en, this message translates to:
  /// **'Take a few minutes for yourself tonight: a short prayer, a sincere dua, a little reflection.'**
  String get holyDayBodyNight;

  /// No description provided for @holyDayBodyDay.
  ///
  /// In en, this message translates to:
  /// **'Give your heart a few minutes today: a short prayer, a sincere dua, a little reflection.'**
  String get holyDayBodyDay;

  /// No description provided for @holyDayThreeMonthsBegan.
  ///
  /// In en, this message translates to:
  /// **'The three holy months began today: Rajab, Sha’ban and Ramadan.'**
  String get holyDayThreeMonthsBegan;

  /// No description provided for @holyDayContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get holyDayContinue;

  /// No description provided for @holyDaySetNightAlarm.
  ///
  /// In en, this message translates to:
  /// **'Set an alarm for tonight'**
  String get holyDaySetNightAlarm;

  /// No description provided for @holyDayNotifTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight: {name}'**
  String holyDayNotifTonight(String name);

  /// No description provided for @imsakiyeTitle.
  ///
  /// In en, this message translates to:
  /// **'Imsakiye'**
  String get imsakiyeTitle;

  /// No description provided for @imsakiyeRamadanYear.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {year}'**
  String imsakiyeRamadanYear(int year);

  /// No description provided for @imsakiyeDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of Ramadan'**
  String imsakiyeDayOf(int day);

  /// No description provided for @imsakiyeUntilImsak.
  ///
  /// In en, this message translates to:
  /// **'Until imsak'**
  String get imsakiyeUntilImsak;

  /// No description provided for @imsakiyeUntilIftar.
  ///
  /// In en, this message translates to:
  /// **'Until iftar'**
  String get imsakiyeUntilIftar;

  /// No description provided for @imsakiyeUntilRamadan.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day to Ramadan} other{{days} days to Ramadan}}'**
  String imsakiyeUntilRamadan(int days);

  /// No description provided for @imsakiyeStarts.
  ///
  /// In en, this message translates to:
  /// **'Begins {date}'**
  String imsakiyeStarts(String date);

  /// No description provided for @imsakiyeImsak.
  ///
  /// In en, this message translates to:
  /// **'Imsak'**
  String get imsakiyeImsak;

  /// No description provided for @imsakiyeIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get imsakiyeIftar;

  /// No description provided for @imsakiyeColDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get imsakiyeColDay;

  /// No description provided for @imsakiyeAccepted.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your fasts'**
  String get imsakiyeAccepted;

  /// No description provided for @sahurAlarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Suhoor alarm'**
  String get sahurAlarmTitle;

  /// No description provided for @sahurAlarmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rings every night of Ramadan, before imsak.'**
  String get sahurAlarmSubtitle;

  /// No description provided for @sahurAlarmNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {when}'**
  String sahurAlarmNext(String when);

  /// No description provided for @sahurLeadTitle.
  ///
  /// In en, this message translates to:
  /// **'How long before imsak?'**
  String get sahurLeadTitle;

  /// No description provided for @sahurLeadMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String sahurLeadMinutes(int minutes);

  /// No description provided for @sahurRingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Suhoor Time'**
  String get sahurRingHeadline;

  /// No description provided for @sahurRingTimeToImsak.
  ///
  /// In en, this message translates to:
  /// **'Time to imsak: {time}'**
  String sahurRingTimeToImsak(String time);

  /// No description provided for @sahurNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Time to get up for suhoor.'**
  String get sahurNotifBody;

  /// No description provided for @kadirInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Laylat al-Qadr is tomorrow night} other{{days} days to Laylat al-Qadr}}'**
  String kadirInDays(int days);

  /// No description provided for @holyDayNotifTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}'**
  String holyDayNotifTomorrow(String name);

  /// No description provided for @holyDayNotifInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days: {name}'**
  String holyDayNotifInDays(String name, int days);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'fa',
    'fr',
    'id',
    'ja',
    'tr',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
