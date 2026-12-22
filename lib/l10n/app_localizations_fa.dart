// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'مناره دیجیتال';

  @override
  String get prayerFajr => 'فجر';

  @override
  String get prayerSunrise => 'طلوع آفتاب';

  @override
  String get prayerDhuhr => 'ظهر';

  @override
  String get prayerAsr => 'عصر';

  @override
  String get prayerMaghrib => 'مغرب';

  @override
  String get prayerIsha => 'عشاء';

  @override
  String get prayerJumuah => 'جمعه';

  @override
  String get prayerIftar => 'افطار';

  @override
  String get prayerSuhoor => 'سحر';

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
  String get suhoorEnds => 'پایان سحر';

  @override
  String get iftarTime => 'وقت افطار';

  @override
  String get upNext => 'وقت بعدی';

  @override
  String get tomorrow => 'فردا';

  @override
  String get nowLabel => 'اکنون';

  @override
  String timeRemaining(String time) {
    return '$time دیگر';
  }

  @override
  String get unknown => 'نامشخص';

  @override
  String get welcome => 'خوش آمدید';

  @override
  String get welcomeSubtitle =>
      'برای شروع با اوقات دقیق نماز، موقعیت مکانی، روش محاسبه و مذهب را تنظیم کنید.';

  @override
  String get continueButton => 'ادامه';

  @override
  String get getStarted => 'شروع';

  @override
  String get close => 'بستن';

  @override
  String get ok => 'تأیید';

  @override
  String get notNow => 'الان نه';

  @override
  String get submit => 'ارسال';

  @override
  String get cancel => 'لغو';

  @override
  String get download => 'دانلود';

  @override
  String get retry => 'تلاش مجدد';

  @override
  String get settings => 'تنظیمات';

  @override
  String get stepLocation => '۱. موقعیت مکانی';

  @override
  String get useCurrentLocation => 'استفاده از موقعیت فعلی';

  @override
  String get locationPurpose =>
      'از موقعیت مکانی شما برای محاسبه اوقات نماز و جهت قبله استفاده می‌شود. می‌توانید شهر را خودتان نیز وارد کنید.';

  @override
  String get enterLocation => 'وارد کردن موقعیت';

  @override
  String get searchLocation => 'جستجوی موقعیت';

  @override
  String get cityOrAddress => 'شهر یا آدرس';

  @override
  String get noLocationSelected => 'موقعیتی انتخاب نشده است';

  @override
  String locationSetTo(String cityName) {
    return 'موقعیت روی $cityName تنظیم شد. اوقات نماز به‌روزرسانی شد.';
  }

  @override
  String get locationUpdated => 'موقعیت به‌روزرسانی و اوقات نماز تازه‌سازی شد.';

  @override
  String get unableToGetLocation =>
      'دریافت موقعیت ممکن نشد. جستجوی دستی را امتحان کنید.';

  @override
  String get stepCalculationMethod => '۲. روش محاسبه';

  @override
  String get stepAsrMadhab => '۳. مذهب عصر';

  @override
  String get stepFullAdhanPack => '۴. بسته اذان کامل';

  @override
  String get adhanPackNote =>
      'اذان اعلان همیشه ۳۰ ثانیه ثابت است. این انتخاب برای اذان کامل هنگام لمس اعلان استفاده می‌شود.';

  @override
  String get methodIsna => 'آمریکای شمالی (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'مجمع جهانی اسلام';

  @override
  String get methodTurkeyDiyanet => 'دیانت ترکیه';

  @override
  String get methodEgyptian => 'مصری';

  @override
  String get methodKarachi => 'کراچی (UISC)';

  @override
  String get methodUmmAlQura => 'ام‌القری (مکه)';

  @override
  String get methodDubai => 'دبی (منطقه خلیج)';

  @override
  String get methodSingapore => 'سنگاپور / جنوب شرق آسیا';

  @override
  String get methodTehran => 'تهران (ایران)';

  @override
  String get methodFranceUoif => 'فرانسه (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'غیر حنفی';

  @override
  String get madhabHanafi => 'حنفی';

  @override
  String get asrMadhab => 'مذهب عصر';

  @override
  String get madhabNonHanafiHint => 'شافعی، مالکی، حنبلی';

  @override
  String get asrMadhabNote =>
      'در حنفی عصر دیرتر آغاز می‌شود (وقتی سایهٔ شیء دو برابر آن شود)؛ در سایر مذاهب زودتر (سایه برابر طول شیء). دیانت و بیشتر جهان از غیرحنفی استفاده می‌کنند.';

  @override
  String get madhabHanafiConfirmTitle => 'عصر حنفی';

  @override
  String get madhabHanafiConfirmBody =>
      'در مذهب حنفی وقت عصر حدود یک ساعت دیرتر از سایر مذاهب آغاز می‌شود. بیشتر تقویم‌های رسمی — از جمله دیانت — عصر استاندارد (غیرحنفی) را به کار می‌برند؛ بنابراین اگر حنفی را انتخاب کنی عصر دیرتر از آن تقویم‌ها نمایش داده می‌شود. آیا می‌خواهی از عصر حنفی استفاده کنی؟';

  @override
  String get madhabHanafiConfirmAccept => 'استفاده از حنفی';

  @override
  String get highLatitudeRule => 'قاعدهٔ عرض‌های بالا';

  @override
  String get highLatitudeRuleNote =>
      'فقط در تابستان و در عرض‌های شمالی (مثل شمال اروپا) که شفق واقعی رخ نمی‌دهد بر فجر و عشا اثر می‌گذارد. اگر مسجد محلی شما متفاوت نیست روی «خودکار» بگذارید.';

  @override
  String get hlrAuto => 'خودکار (پیشنهادی)';

  @override
  String get hlrAutoHint => 'بهترین قاعده برای روش شما';

  @override
  String get hlrAngle => 'بر اساس زاویه';

  @override
  String get hlrAngleHint => 'متناسب با شب کوتاه';

  @override
  String get hlrSeventh => 'یک‌هفتم شب';

  @override
  String get hlrSeventhHint => 'یک‌هفتم ثابت شب';

  @override
  String get hlrMidnight => 'نیمهٔ شب';

  @override
  String get hlrMidnightHint => 'میانهٔ غروب تا طلوع';

  @override
  String get hlrNearestDay => 'دیانت';

  @override
  String get hlrNearestDayHint => 'برآورد دیانت برای عرض‌های بالا';

  @override
  String get timeFormat => 'قالب زمان';

  @override
  String get tfSystem => 'خودکار (دستگاه)';

  @override
  String get tfH12 => '۱۲ ساعته (ق.ظ/ب.ظ)';

  @override
  String get tfH24 => '۲۴ ساعته';

  @override
  String get advancedSettings => 'پیشرفته';

  @override
  String get fineTuneTitle => 'تنظیم دقیق (دقیقه)';

  @override
  String get fineTuneNote =>
      'هر وقت را چند دقیقه جابه‌جا کن تا با مسجد محلی یا تقویمت هماهنگ شود.';

  @override
  String get scrollForAllTimes => 'همهٔ اوقات در پایین';

  @override
  String get location => 'موقعیت مکانی';

  @override
  String get calculation => 'محاسبه';

  @override
  String get notifications => 'اعلان‌ها';

  @override
  String get adhanAudio => 'صدای اذان';

  @override
  String get supportAndTrust => 'حمایت و اعتماد';

  @override
  String get permissionNeeded => 'نیاز به مجوز';

  @override
  String get pleaseAllowNotifications =>
      'لطفاً اعلان‌ها را در تنظیمات آیفون فعال کنید.';

  @override
  String get fullAdhanOnNotificationTap => 'پخش اذان کامل با لمس اعلان';

  @override
  String get playDuaAfterAdhan => 'پخش دعا بعد از اذان';

  @override
  String get lockScreenTimeline => 'جدول زمانی نماز در صفحه قفل';

  @override
  String get whatsNewTitle => 'تازه‌ها';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'جدول زمانی نماز در صفحه قفل: نمازهای روز را در یک نگاه روی صفحه قفل و Dynamic Island ببینید. هر زمان می‌توانید از تنظیمات ← جدول زمانی نماز در صفحه قفل آن را خاموش کنید.';

  @override
  String get whatsNewLockStepTitle => 'در صفحه قفل';

  @override
  String get whatsNewLockStepBody =>
      'روز نمازت در یک نگاه: نماز فعلی، جدول زمانی و شمارش معکوس زنده تا نماز بعدی؛ حتی وقتی گوشی قفل است به‌روز می‌شود.';

  @override
  String get whatsNewSettingsStepTitle => 'هر وقت خواستی خاموشش کن';

  @override
  String get whatsNewSettingsStepBody =>
      'اگر نمی‌خواهی در صفحه قفل نمایش داده شود، تنظیمات را باز کن و «جدول زمانی نماز در صفحه قفل» را خاموش کن.';

  @override
  String get whatsNewNext => 'بعدی';

  @override
  String get whatsNewGotIt => 'باشه';

  @override
  String adhanPackLabel(String packName) {
    return 'بسته اذان: $packName';
  }

  @override
  String get adhanPacks => 'بسته‌های اذان';

  @override
  String get downloadAdhanPack => 'دانلود بسته اذان';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return '$packName روی دستگاه شما دانلود خواهد شد. ادامه می‌دهید؟';
  }

  @override
  String get downloadingAdhanPack => 'در حال دانلود بسته اذان...';

  @override
  String downloadFailed(String error) {
    return 'دانلود ناموفق: $error';
  }

  @override
  String packDownloaded(String packName) {
    return '$packName دانلود شد.';
  }

  @override
  String get sendFeedback => 'ارسال بازخورد';

  @override
  String get sendFeedbackSubtitle => 'باز کردن فرم سریع';

  @override
  String get widgetSetup => 'تنظیم ویجت';

  @override
  String get widgetSetupSubtitle =>
      'نحوه افزودن و به‌روزرسانی ویجت زنده صفحه اصلی.';

  @override
  String get privacyNotes => 'نکات حریم خصوصی';

  @override
  String get privacyNotesSubtitle =>
      'نحوه مدیریت داده‌ها روی دستگاه را بخوانید.';

  @override
  String get qurbTileTitle => 'قُرب: ذکر و تسبیح';

  @override
  String get qurbTileSubtitle => 'برنامه دیگر ما برای ذکر و تسبیح';

  @override
  String get thankYouForUsing => 'از استفاده شما از مناره دیجیتال سپاسگزاریم.';

  @override
  String get appAlwaysFree =>
      'این برنامه همیشه بدون تبلیغ و رایگان خواهد ماند.';

  @override
  String get rateDigitalMinaret => 'امتیاز به مناره دیجیتال';

  @override
  String get couldNotOpenLink => 'باز کردن لینک روی این دستگاه ممکن نشد.';

  @override
  String couldNotPlayPreview(String error) {
    return 'پخش پیش‌نمایش اذان ممکن نشد: $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return 'زمان‌بندی کامل اعلان‌ها ممکن نشد: $error';
  }

  @override
  String couldNotContinue(String error) {
    return 'ادامه ممکن نشد. لطفاً دوباره تلاش کنید. ($error)';
  }

  @override
  String get hadithOfTheDay => 'حدیث روز';

  @override
  String get ramadanDua => 'دعای رمضان';

  @override
  String get verseFromQuran => 'آیه‌ای از قرآن';

  @override
  String get hadithBody =>
      'ماه رمضان بر شما فرا رسیده است، ماه مبارکی که خداوند روزه آن را بر شما واجب کرده است. (نسائی)';

  @override
  String get duaBody =>
      'خدایا، از تو محبتت را می‌خواهم، و محبت کسانی که تو را دوست دارند، و اعمالی که مرا به محبت تو نزدیک‌تر کند.';

  @override
  String get verseBody =>
      'ای کسانی که ایمان آورده‌اید، روزه بر شما واجب شده، همان‌گونه که بر پیشینیان شما واجب شده بود، تا پرهیزگار شوید. (بقره ۱۸۳)';

  @override
  String get purchaseDidNotComplete => 'خرید تکمیل نشد.';

  @override
  String get thankYou => 'سپاسگزاریم';

  @override
  String get feedbackSubject => 'بازخورد برای مناره دیجیتال';

  @override
  String get mailCouldNotBeOpened => 'برنامه ایمیل باز نشد.';

  @override
  String get openMailApp => 'باز کردن برنامه ایمیل';

  @override
  String get subject => 'موضوع';

  @override
  String get yourFeedback => 'بازخورد شما';

  @override
  String get feedbackHint =>
      'این کار برنامه ایمیل پیش‌فرض شما را با فیلدهای از پیش پر شده باز می‌کند.';

  @override
  String get privacyNoAccountRequired => 'نیازی به حساب کاربری نیست';

  @override
  String get privacyNoAccountBody =>
      'می‌توانید بدون ایجاد حساب کاربری یا اشتراک‌گذاری اطلاعات شخصی از برنامه استفاده کنید.';

  @override
  String get privacyLocationOnDevice => 'موقعیت مکانی روی دستگاه می‌ماند';

  @override
  String get privacyLocationBody =>
      'موقعیت مکانی فقط برای محاسبه اوقات نماز استفاده می‌شود و به صورت محلی روی گوشی شما ذخیره می‌شود.';

  @override
  String get privacyNoAds => 'بدون تبلیغ، بدون ردیاب';

  @override
  String get privacyNoAdsBody =>
      'این برنامه هیچ SDK تبلیغاتی و هیچ ردیابی تحلیلی به صورت پیش‌فرض ندارد.';

  @override
  String get privacyNotificationsLocal => 'اعلان‌ها محلی هستند';

  @override
  String get privacyNotificationsBody =>
      'اعلان‌های نماز مستقیماً روی دستگاه زمان‌بندی و اجرا می‌شوند.';

  @override
  String get privacyFeedbackOptIn => 'بازخورد اختیاری است';

  @override
  String get privacyFeedbackBody =>
      'اگر بازخورد را لمس کنید، برنامه ایمیل پیش‌فرض شما باز می‌شود. هیچ چیزی به صورت خودکار ارسال نمی‌شود.';

  @override
  String get widgetSetupTitle => 'تنظیم ویجت';

  @override
  String get widgetLiveTitle => 'ویجت زنده';

  @override
  String get widgetLiveBody =>
      'ویجت نماز فعلی، نماز بعدی و زمان باقی‌مانده را نشان می‌دهد. داده‌ها هنگام محاسبه/همگام‌سازی اوقات نماز به‌روز می‌شوند و خط زمانی هر دقیقه تازه‌سازی می‌شود.';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'صفحه اصلی را لمس طولانی کنید > + > مناره دیجیتال > اندازه را انتخاب کنید > افزودن ویجت.\nاگر بعد از به‌روزرسانی ظاهر نشد: ویجت را حذف کنید، برنامه را یک بار باز کنید، سپس دوباره اضافه کنید.';

  @override
  String get widgetAndroidTitle => 'اندروید';

  @override
  String get widgetAndroidBody =>
      'صفحه اصلی را لمس طولانی کنید > ویجت‌ها > مناره دیجیتال.\nاگر قدیمی شد: ویجت را حذف و دوباره اضافه کنید و برنامه را یک بار باز کنید تا اوقات تازه ارسال شود.';

  @override
  String get widgetTypographyTitle => 'تایپوگرافی';

  @override
  String get widgetTypographyBody =>
      'تایپوگرافی ویجت با سبک برنامه (Cinzel + Manrope) در هر دو iOS و اندروید هماهنگ است.';

  @override
  String get language => 'زبان';

  @override
  String get hijriMuharram => 'محرّم';

  @override
  String get hijriSafar => 'صفر';

  @override
  String get hijriRabiAwwal => 'ربیع‌الاول';

  @override
  String get hijriRabiThani => 'ربیع‌الثانی';

  @override
  String get hijriJumadaAwwal => 'جمادی‌الاول';

  @override
  String get hijriJumadaThani => 'جمادی‌الثانی';

  @override
  String get hijriRajab => 'رجب';

  @override
  String get hijriShaaban => 'شعبان';

  @override
  String get hijriRamadan => 'رمضان';

  @override
  String get hijriShawwal => 'شوال';

  @override
  String get hijriDhuAlQadah => 'ذوالقعده';

  @override
  String get hijriDhuAlHijjah => 'ذوالحجه';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return '$day $month $year هـ.ق';
  }

  @override
  String get eidAlFitr => 'نماز عید فطر';

  @override
  String get eidAlAdha => 'نماز عید قربان';

  @override
  String get qibla => 'قبله';

  @override
  String get towardsTheQibla => 'جهت قبله';

  @override
  String get compassNotAvailable => 'حسگر قطب‌نما در این دستگاه موجود نیست.';

  @override
  String get locationRequiredForQibla =>
      'برای تعیین جهت قبله به موقعیت مکانی نیاز است.';

  @override
  String get paTitle => 'زنگ نماز';

  @override
  String get paHowItWorks => 'زنگ هشدار چگونه کار می‌کند؟';

  @override
  String get paTahajjudAlarm => 'زنگ تهجد';

  @override
  String get paSabahAlarm => 'زنگ صبح';

  @override
  String get paPresetLastThird => 'ثلث آخر شب';

  @override
  String get paPresetLastThirdSubtitle => 'زمان بیداری پیشنهادی';

  @override
  String get paPresetLastSixth => 'یک‌ششم پایانی شب';

  @override
  String get paPresetLastSixthSubtitle => 'تهجد کوتاه / دیرترین بیداری';

  @override
  String get paBadgeMostVirtuous => 'فضیلت‌مندترین زمان';

  @override
  String get paCustomTime => 'زمان دلخواه';

  @override
  String paRangeBetween(String start, String end) {
    return 'بین $start تا $end';
  }

  @override
  String get paSelect => 'انتخاب';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return 'طلوع آفتاب $shuruq · دیرترین $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return '$minutes دقیقه پیش از طلوع آفتاب';
  }

  @override
  String paMinutesBeforeFajr(int minutes) {
    return '$minutes دقیقه پیش از فجر';
  }

  @override
  String paTahajjudFajrInfo(String fajr) {
    return 'فجر $fajr';
  }

  @override
  String get paSaved => 'تنظیمات زنگ شما ذخیره شد.';

  @override
  String get paSave => 'ذخیره';

  @override
  String paClampedNotice(String time) {
    return 'زمان شما به بازه مجاز تنظیم شد: $time';
  }

  @override
  String get paTooShortTahajjud =>
      'این شب برای تعیین زمان دلخواه تهجد کوتاه است.';

  @override
  String get paTooShortSabah =>
      'فاصله بین فجر و طلوع آفتاب برای زمان دلخواه کوتاه است.';

  @override
  String get paNeedLocation =>
      'ابتدا موقعیت مکانی خود را تعیین کنید تا بتوانید زنگ بگذارید.';

  @override
  String get paGuideTitle => 'راهنمای زنگ';

  @override
  String get paGuideIntro =>
      'شب از اذان مغرب تا اذان صبح ادامه دارد و به بخش‌هایی تقسیم می‌شود. زنگ شما را در بخش مناسب بیدار می‌کند.';

  @override
  String get paNightJourney => 'سیر شبانه';

  @override
  String get paMarkerEvening => 'مغرب';

  @override
  String get paMarkerFajr => 'فجر';

  @override
  String get paGuideAlarmTeaser =>
      'تعویق، وظیفه راه‌رفتن، هشدار اضطراری و واگذاری به اذان صبح';

  @override
  String get paAlarmBlock1Heading => 'خاموش‌کردن با راه‌رفتن';

  @override
  String get paAlarmBlock1Body =>
      'برای قطع زنگ باید واقعاً از جا برخیزید و چند قدم بردارید. یک تکان دادن یا باز کردن قفل صفحه کافی نیست. این بخش فقط تأیید می‌کند که از جا برخاسته‌اید؛ نماز را تشخیص نمی‌دهد.';

  @override
  String get paAlarmBlock2Heading => 'تعویق هوشمند';

  @override
  String get paAlarmBlock2Body =>
      'هرچه زمان کمتر می‌شود، فاصله تعویق کوتاه‌تر می‌شود؛ پس از سه بار تعویق، تنها با فاصله یک‌دقیقه‌ای زنگ می‌زند. در ۱۰ دقیقه پایانی، تعویق به‌کلی غیرفعال است.';

  @override
  String get paAlarmBlock3Heading => 'هشدار اضطراری';

  @override
  String get paAlarmBlock3Body =>
      'هنگامی که دقایق پایانی فرا می‌رسد و هنوز در بستر هستید، زنگ به بالاترین سطح خود می‌رسد و به‌گونه‌ای هشدار می‌دهد که نتوانید آن را نادیده بگیرید.';

  @override
  String get paAlarmBlock4Heading => 'واگذاری به اذان صبح';

  @override
  String get paAlarmBlock4Body =>
      'با فرا رسیدن فجر، دوره تهجد پایان می‌یابد و کنترل به زنگ صبح سپرده می‌شود.';

  @override
  String get paRingTahajjudHeadline => 'وقت تهجد';

  @override
  String get paRingSabahHeadline => 'نماز صبح';

  @override
  String paRingTimeToFajr(String time) {
    return 'تا اذان فجر: $time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return 'تا طلوع آفتاب: $time';
  }

  @override
  String get paRingEmergency =>
      'فوری: زمان رو به پایان است و هنوز در بستر هستید!';

  @override
  String get paRingWalkToStop => 'برای خاموش‌کردن زنگ راه بروید';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total قدم';
  }

  @override
  String get paRingNotShake => 'یک تکان دادن یا باز کردن قفل صفحه کافی نیست.';

  @override
  String get paRingSnooze => 'تعویق';

  @override
  String get paRingSnoozeShort => 'تعویق (۱ دقیقه)';

  @override
  String get paRingSnoozeOff => 'تعویق خاموش';

  @override
  String get paRingSnoozeDenied =>
      'زمان کم است — تعویق خاموش است. لطفاً برخیزید و راه بروید.';

  @override
  String get paNotifChannelDesc => 'زنگ تهجد و نماز صبح';

  @override
  String get paNotifTahajjudBody =>
      'برخیزید — برای نماز شب وقت هست. برای خاموش‌کردن راه بروید.';

  @override
  String get paNotifSabahBody =>
      'طلوع آفتاب نزدیک است. برای نماز صبح برخیزید؛ برای خاموش‌کردن راه بروید.';

  @override
  String get paMissedTahajjud =>
      'تهجد را از دست دادید — برای اذان صبح بیدار شدید.';

  @override
  String get paSettingsSubtitle =>
      'زنگی که شما را برای تهجد و فجر از بستر بیرون می‌آورد';

  @override
  String get paSettingsHowItWorksSubtitle =>
      'تقسیم شب، وظیفه راه‌رفتن و واگذاری به اذان صبح';

  @override
  String get paRepeat => 'تکرار';

  @override
  String get paEveryDay => 'هر روز';

  @override
  String get paRequireWalk => 'خاموش کردن با راه رفتن';

  @override
  String get paRequireWalkSubtitle => 'با چند قدم راه رفتن از رختخواب بلند شو';

  @override
  String get paRingDismiss => 'خاموش کردن';

  @override
  String get paDemoTitle => 'آزمایش هشدار';

  @override
  String get paDemoSubtitle =>
      'برای اطمینان از کارکرد روی این دستگاه، یک هشدار یک‌بارمصرف تنظیم کنید';

  @override
  String get paDemoIn10s => '۱۰ ثانیه بعد';

  @override
  String get paDemoIn1m => '۱ دقیقه بعد';

  @override
  String get paDemoScheduled =>
      'هشدار آزمایشی تنظیم شد. صفحه را قفل کنید — به‌زودی به صدا درمی‌آید.';

  @override
  String get paAlarmSound => 'صدای هشدار';

  @override
  String get paSoundClassic => 'کلاسیک';

  @override
  String get paSoundChime => 'زنگوله';

  @override
  String get paSoundPulse => 'ضربان';

  @override
  String get paSoundMarimba => 'ماریمبا';

  @override
  String get paSoundDigital => 'دیجیتال';

  @override
  String get paSoundKalimba => 'کالیمبا';

  @override
  String get paSoundHarp => 'چنگ';

  @override
  String get paSoundBirdsong => 'آواز پرندگان';

  @override
  String get paSoundGentle => 'بیداری آرام';

  @override
  String get paSoundRipple => 'موج';

  @override
  String get paSoundLoud => 'بلند';

  @override
  String get paGaitUnavailable => 'گام‌ها شناسایی نمی‌شوند — دستی خاموش کنید';

  @override
  String get premium => 'پرمیوم';

  @override
  String get premiumSubtitle =>
      'از برنامه حمایت کنید — همه امکانات برای همه رایگان می‌ماند.';

  @override
  String get premiumExplanation =>
      'Digital Minaret کاملاً رایگان است: بدون تبلیغات و بدون امکانات قفل‌شده — و همین‌طور خواهد ماند. پرمیوم چیزی را باز نمی‌کند؛ اشتراک شما هزینه‌های سرور، نگهداری و توسعه را پوشش می‌دهد و به نشانه تشکر نشان حامی دریافت می‌کنید.';

  @override
  String premiumPerYear(String price) {
    return '$price / سال';
  }

  @override
  String get premiumJoin => 'پیوستن به پرمیوم';

  @override
  String get premiumActiveTitle => 'شما حامی هستید';

  @override
  String get premiumActiveMessage =>
      'از حمایت شما از Digital Minaret سپاسگزاریم. کمک شما هزینه‌های سرور و توسعه را پوشش می‌دهد و برنامه را برای همه رایگان نگه می‌دارد.';

  @override
  String get supporterBadge => 'حامی';

  @override
  String get restorePurchases => 'بازیابی خریدها';

  @override
  String get restoreDone => 'خریدهای شما بازیابی شد.';

  @override
  String get restoreNone => 'خرید قبلی یافت نشد.';

  @override
  String get manageSubscription => 'مدیریت اشتراک';

  @override
  String get premiumUnavailable =>
      'پرمیوم در حال حاضر در دسترس نیست. بعداً دوباره امتحان کنید.';

  @override
  String get premiumLegal =>
      'سالانه تمدید می‌شود. هر زمان می‌توانید از تنظیمات حساب فروشگاه لغو کنید.';

  @override
  String get termsOfUse => 'شرایط استفاده (EULA)';

  @override
  String get privacyPolicy => 'سیاست حفظ حریم خصوصی';

  @override
  String get rateCardBody =>
      'Digital Minaret رایگان و بدون تبلیغات است. چند کلمه از شما در فروشگاه به دیگران کمک می‌کند آن را پیدا کنند.';

  @override
  String get rateCardButton => 'ثبت نظر';

  @override
  String get premiumPromptBody =>
      'Digital Minaret کاملاً رایگان است و همیشه همین‌طور خواهد ماند — پرمیوم هیچ امکان جدیدی را باز نمی‌کند. اگر مایلید در هزینه‌های سرور، نگهداری و توسعه برنامه‌های مفیدی مانند این کمک کنید، حامی پرمیوم شدن راهی کوچک و اختیاری برای این کار است. هیچ فشاری نیست — از استفاده شما از برنامه سپاسگزاریم.';

  @override
  String get premiumPromptCta => 'مشاهده پرمیوم';

  @override
  String get paPrayerTimesAlarm => 'هشدار اوقات نماز';

  @override
  String get paPrayerTimesAlarmSubtitle =>
      'اختیاری: یک هشدار ساده در نمازهایی که انتخاب می‌کنید، بدون نیاز به راه رفتن.';

  @override
  String get paPrayerAlarmLead => 'زمان زنگ';

  @override
  String get paPrayerAlarmOnTime => 'سر وقت';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return '$minutes دقیقه قبل';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return 'وقت $prayer';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayer تا $minutes دقیقه دیگر';
  }

  @override
  String get paAlarmKitDenied =>
      'ذخیره شد. برای زنگ زدن در حالت بی‌صدا، در تنظیمات اجازهٔ هشدارها را به Digital Minaret بدهید.';

  @override
  String get paEdit => 'ویرایش';

  @override
  String get paAutoSave => 'تغییرات خودکار ذخیره می‌شوند';

  @override
  String get paNoPrayersPicked => 'نمازی انتخاب نشده';

  @override
  String get paRingDhikrToStop => 'برای خاموش کردن ذکر بگو';

  @override
  String get paDhikrTapHint => 'با هر بار گفتن ذکر، صفحه را لمس کن';

  @override
  String paDhikrPace(int count) {
    return 'بدون عجله · حداکثر $count بار در هر ۱۰ ثانیه';
  }

  @override
  String get paDhikrTooFast =>
      'خیلی سریع بود؛ شمارش از صفر شروع شد. با هر لمس ذکر را بگو.';

  @override
  String get paDhikrDoneTitle => 'قبول باشد';

  @override
  String get paDhikrDoneBody => 'زنگ خاموش شد. نمازت مبارک.';

  @override
  String get paDhikrQurbTitle => 'این شمارنده از Qurb است';

  @override
  String get paDhikrQurbBody =>
      'برای اذکار و اهداف روزانه‌ات Qurb را امتحان کن.';

  @override
  String get paDhikrQurbButton => 'دریافت';

  @override
  String get paDhikrClose => 'بستن';

  @override
  String get paMissionTitle => 'زنگ چطور خاموش شود؟';

  @override
  String get paMissionNone => 'عادی';

  @override
  String get paMissionNoneSub => 'لمس برای خاموش کردن، با چرت';

  @override
  String get paMissionWalk => 'راه رفتن';

  @override
  String get paMissionDhikr => 'ذکر';

  @override
  String get paMissionDhikrSub => 'هر بار یک ذکر تصادفی را بشمار (۳۳ تا ۱۲۹)';

  @override
  String get paMissionSink => 'روشویی';

  @override
  String get paMissionSinkSub => 'عکس روشویی‌ات با آب روان';

  @override
  String get paMissionSoon => 'به‌زودی';

  @override
  String get paDhikrMeaning1 =>
      'خدا را با ستایشش تسبیح می‌گویم؛ پاک و منزه است خدای بزرگ.';

  @override
  String get paDhikrMeaning2 =>
      'معبودی جز تو نیست، پاک و منزهی؛ به‌راستی من از ستمکاران بودم. (انبیاء ۸۷)';

  @override
  String get paDhikrMeaning3 => 'معبودی جز خدا نیست.';

  @override
  String get paDhikrMeaning4 => 'خدایا، بر سرور ما محمد درود فرست.';

  @override
  String get paDhikrMeaning5 => 'از خدا آمرزش می‌خواهم.';

  @override
  String get paDhikrMeaning6 => 'خدا از هر عیبی پاک و منزه است.';

  @override
  String get paDhikrMeaning7 => 'ستایش از آنِ خداست.';

  @override
  String get paDhikrMeaning8 => 'خدا بزرگ‌تر است.';

  @override
  String get paDhikrMeaning9 => 'ای خدای لطیف و مهربان.';

  @override
  String get paDhikrMeaning10 => 'نماز از خواب بهتر است.';

  @override
  String get paSuggestCardTitle => 'روشی برای بیدار شدن برای نماز داری؟';

  @override
  String get paSuggestCardBody =>
      'پیشنهادش کن؛ بهترین ایده‌ها ممکن است راه‌های تازه‌ای برای خاموش کردن زنگ شوند.';

  @override
  String get paSuggestTitle => 'پیشنهاد روش';

  @override
  String get paSuggestIntro =>
      'چه چیزی کمکت می‌کند برای نماز بلند شوی؟ با ما در میان بگذار. ایده‌هایی که برای خیلی‌ها کار می‌کنند ممکن است راه‌های تازه‌ای برای خاموش کردن زنگ شوند.';

  @override
  String get paSuggestKindLabel => 'چه نوع روشی؟';

  @override
  String get paSuggestKindTask => 'یک کار';

  @override
  String get paSuggestKindSound => 'یک صدا';

  @override
  String get paSuggestKindHabit => 'یک عادت';

  @override
  String get paSuggestKindOther => 'دیگر';

  @override
  String get paSuggestMethodLabel => 'روشت در یک جمله';

  @override
  String get paSuggestMethodHint => 'مثلاً: وضو گرفتن پیش از خاموش کردن زنگ';

  @override
  String get paSuggestDetailsLabel => 'چطور کار می‌کند؟ (اختیاری)';

  @override
  String get paSuggestNameLabel => 'نامت (اختیاری)';

  @override
  String get paSuggestSend => 'باز کردن ایمیل برای ارسال';

  @override
  String get paSuggestNote =>
      'برنامهٔ ایمیلت با همه‌چیز پرشده باز می‌شود؛ فقط ارسال را بزن.';

  @override
  String get paRingSinkToStop => 'برای خاموش کردن به روشویی برو';

  @override
  String get paSinkSetupTitle => 'روشویی تو';

  @override
  String get paSinkSetupIntro =>
      'از روشویی‌ای که کنارش وضو می‌گیری ۳ عکس بگیر. وقتی زنگ به صدا درآمد، دوباره از آن عکس می‌گیری و آب را باز می‌کنی.';

  @override
  String get paSinkShot1 => 'چراغ روشن، از روبه‌رو';

  @override
  String get paSinkShot2 => 'یک قدم آن‌طرف‌تر';

  @override
  String get paSinkShot3 => 'نور کم، مثل شب';

  @override
  String get paSinkTapToShoot => 'برای عکس گرفتن بزن';

  @override
  String get paSinkPrivacy =>
      'شیر آب و کاسهٔ روشویی در کادر باشند. عکس‌ها از گوشی‌ات بیرون نمی‌روند.';

  @override
  String get paSinkSave => 'ذخیره';

  @override
  String get paSinkChange => 'عکس‌های روشویی · تغییر';

  @override
  String get paSinkTryTitle => 'پیش از زنگ امتحان کن';

  @override
  String get paSinkTryPhoto => 'امتحان عکس';

  @override
  String get paSinkTryWater => 'امتحان صدای آب';

  @override
  String get paSinkTryMatch => 'این روشویی توست';

  @override
  String get paSinkTryNoMatch => 'این شبیه روشویی تو نیست';

  @override
  String paSinkScore(String score, String limit) {
    return 'تفاوت $score · حد $limit';
  }

  @override
  String paSinkWaterLevel(int percent) {
    return 'صدای آب: $percent٪';
  }

  @override
  String get paSinkCameraDenied =>
      'دسترسی به دوربین خاموش است. از تنظیمات › Digital Minaret روشنش کن.';

  @override
  String get paSinkMicDenied =>
      'دسترسی به میکروفون خاموش است و صدای آب شنیده نمی‌شود. از تنظیمات › Digital Minaret روشنش کن.';

  @override
  String get paSinkNotSetUp =>
      'عکس‌های روشویی نیست؛ این زنگ با یک لمس خاموش می‌شود.';

  @override
  String paSinkStep(int n) {
    return 'مرحلهٔ $n از ۲';
  }

  @override
  String get paSinkGoTitle => 'به روشویی برو و آب را باز کن';

  @override
  String get paSinkGoBody =>
      'بعد از روشویی از زاویهٔ عکس‌های ذخیره‌شده عکس بگیر.';

  @override
  String get paSinkOpenCamera => 'باز کردن دوربین';

  @override
  String get paSinkChecking => 'در حال بررسی…';

  @override
  String get paSinkNoMatch =>
      'این شبیه روشویی تو نیست. از زاویهٔ عکس‌های ذخیره‌شده دوباره امتحان کن.';

  @override
  String get paSinkSkipPhoto => 'عکس جواب نمی‌دهد؟ برو به مرحلهٔ آب';

  @override
  String get paSinkRecognized => 'روشویی شناخته شد';

  @override
  String get paSinkListening => 'در حال گوش دادن به آب روان…';

  @override
  String get paSinkListeningBody =>
      'گوشی را نزدیک شیر آب نگه دار. هنگام گوش دادن زنگ ساکت است.';

  @override
  String get paSinkNoWater => 'صدای آب را نشنیدم. شیر را کمی بیشتر باز کن.';

  @override
  String get paSinkListenAgain => 'دوباره گوش بده';

  @override
  String get paSinkDoneTitle => 'آب جاری است';

  @override
  String get paSinkDoneBody => 'زنگ خاموش شد. وضو بگیر؛ نماز منتظر توست.';

  @override
  String get homeLayout => 'صفحهٔ اصلی';

  @override
  String get homeLayoutPickerTitle => 'صفحهٔ اصلی خود را انتخاب کنید';

  @override
  String get homeLayoutNextFocus => 'اول نماز بعدی';

  @override
  String get homeLayoutNextFocusDesc =>
      'نماز بعدی بزرگ است و وقت فعلی کوچک در بالای آن.';

  @override
  String get homeLayoutCurrentFocus => 'اول وقت فعلی';

  @override
  String get homeLayoutCurrentFocusDesc =>
      'وقت فعلی بزرگ است و نماز بعدی کوچک در پایین آن.';

  @override
  String get homeLayoutClassic => 'کلاسیک';

  @override
  String get homeLayoutClassicDesc =>
      'طرح اصلی: وقت فعلی بزرگ، نماز بعدی در یک خط.';

  @override
  String get homeLayoutAllTimes => 'همهٔ اوقات با هم';

  @override
  String get homeLayoutAllTimesDesc =>
      'همهٔ اوقات نماز در یک صفحه، بدون پیمایش.';

  @override
  String get homeLayoutSelected => 'انتخاب‌شده';

  @override
  String get homeLayoutUse => 'استفاده از این طرح';

  @override
  String get homeLayoutSwipeHint => 'برای طرح‌های بیشتر بکشید';

  @override
  String get homeLayoutDay => 'روز';

  @override
  String get homeLayoutNight => 'شب';

  @override
  String get settingOn => 'روشن';

  @override
  String get settingOff => 'خاموش';

  @override
  String get holyDayThreeMonths => 'آغاز سه ماه مبارک';

  @override
  String get holyDayRegaib => 'لیلة الرغائب';

  @override
  String get holyDayMirac => 'شب معراج';

  @override
  String get holyDayBerat => 'شب برات';

  @override
  String get holyDayRamadanStart => 'نخستین روز رمضان';

  @override
  String get holyDayKadir => 'شب قدر';

  @override
  String get holyDayEidFitr => 'عید فطر';

  @override
  String get holyDayEidAdha => 'عید قربان';

  @override
  String get holyDayHijriNewYear => 'سال نو هجری';

  @override
  String get holyDayAshura => 'روز عاشورا';

  @override
  String get holyDayMevlid => 'میلاد پیامبر';

  @override
  String holyDayNightOf(String date) {
    return '$date، شب';
  }

  @override
  String get holyDayGreetKandil => 'شبت مبارک';

  @override
  String get holyDayGreetKadir => 'شب قدرت مبارک';

  @override
  String get holyDayGreetRamadan => 'رمضان مبارک';

  @override
  String get holyDayGreetEid => 'عیدت مبارک';

  @override
  String get holyDayGreetNewYear => 'سال نو هجری مبارک';

  @override
  String get holyDayGreetAshura => 'روز عاشورا';

  @override
  String get holyDayGreetThreeMonths => 'سه ماه مبارک بر تو';

  @override
  String get holyDayBodyNight =>
      'امشب چند دقیقه برای خودت وقت بگذار: چند رکعت نماز، دعایی از ته دل، کمی تفکر.';

  @override
  String get holyDayBodyDay =>
      'امروز چند دقیقه به دلت فرصت بده: چند رکعت نماز، دعایی از ته دل، کمی تفکر.';

  @override
  String get holyDayThreeMonthsBegan =>
      'سه ماه مبارک امروز آغاز شد: رجب، شعبان و رمضان.';

  @override
  String get holyDayContinue => 'ادامه';

  @override
  String get holyDaySetNightAlarm => 'برای امشب زنگ هشدار بگذار';

  @override
  String holyDayNotifTonight(String name) {
    return 'امشب: $name';
  }

  @override
  String get imsakiyeTitle => 'امساکیه';

  @override
  String imsakiyeRamadanYear(int year) {
    return 'رمضان $year';
  }

  @override
  String imsakiyeDayOf(int day) {
    return 'روز $day رمضان';
  }

  @override
  String get imsakiyeUntilImsak => 'تا امساک';

  @override
  String get imsakiyeUntilIftar => 'تا افطار';

  @override
  String imsakiyeUntilRamadan(int days) {
    return '$days روز تا رمضان';
  }

  @override
  String imsakiyeStarts(String date) {
    return 'آغاز: $date';
  }

  @override
  String get imsakiyeImsak => 'امساک';

  @override
  String get imsakiyeIftar => 'افطار';

  @override
  String get imsakiyeColDay => 'روز';

  @override
  String get imsakiyeAccepted => 'خداوند روزه‌هایتان را بپذیرد';

  @override
  String get sahurAlarmTitle => 'زنگ سحری';

  @override
  String get sahurAlarmSubtitle => 'هر شب رمضان، پیش از امساک زنگ می‌زند.';

  @override
  String sahurAlarmNext(String when) {
    return 'بعدی: $when';
  }

  @override
  String get sahurLeadTitle => 'چقدر پیش از امساک؟';

  @override
  String sahurLeadMinutes(int minutes) {
    return '$minutes دقیقه';
  }

  @override
  String get sahurRingHeadline => 'وقت سحری';

  @override
  String sahurRingTimeToImsak(String time) {
    return 'تا امساک: $time';
  }

  @override
  String get sahurNotifBody => 'وقت بیدار شدن برای سحری است.';

  @override
  String kadirInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days روز تا شب قدر',
      one: 'شب قدر فرداشب است',
    );
    return '$_temp0';
  }

  @override
  String holyDayNotifTomorrow(String name) {
    return 'فردا: $name';
  }

  @override
  String holyDayNotifInDays(String name, int days) {
    return '$days روز دیگر: $name';
  }
}
