// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ڈیجیٹل مینارہ';

  @override
  String get prayerFajr => 'فجر';

  @override
  String get prayerSunrise => 'طلوع آفتاب';

  @override
  String get prayerDhuhr => 'ظہر';

  @override
  String get prayerAsr => 'عصر';

  @override
  String get prayerMaghrib => 'مغرب';

  @override
  String get prayerIsha => 'عشاء';

  @override
  String get prayerJumuah => 'جمعہ';

  @override
  String get prayerIftar => 'افطار';

  @override
  String get prayerSuhoor => 'سحری';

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
  String get suhoorEnds => 'سحری ختم';

  @override
  String get iftarTime => 'افطار کا وقت';

  @override
  String get upNext => 'اگلا وقت';

  @override
  String get tomorrow => 'کل';

  @override
  String get nowLabel => 'ابھی';

  @override
  String timeRemaining(String time) {
    return '$time باقی';
  }

  @override
  String get unknown => 'نامعلوم';

  @override
  String get welcome => 'خوش آمدید';

  @override
  String get welcomeSubtitle =>
      'درست نماز اوقات کے لیے مقام، حساب کا طریقہ اور مذہب منتخب کریں۔';

  @override
  String get continueButton => 'جاری رکھیں';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get close => 'بند کریں';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get notNow => 'ابھی نہیں';

  @override
  String get submit => 'جمع کرائیں';

  @override
  String get cancel => 'منسوخ';

  @override
  String get download => 'ڈاؤن لوڈ';

  @override
  String get retry => 'دوبارہ کوشش';

  @override
  String get settings => 'ترتیبات';

  @override
  String get stepLocation => '1. مقام';

  @override
  String get useCurrentLocation => 'موجودہ مقام استعمال کریں';

  @override
  String get locationPurpose =>
      'آپ کا مقام نماز کے اوقات اور قبلہ کی سمت معلوم کرنے کے لیے استعمال ہوتا ہے۔ آپ شہر خود بھی درج کر سکتے ہیں۔';

  @override
  String get enterLocation => 'مقام درج کریں';

  @override
  String get searchLocation => 'مقام تلاش کریں';

  @override
  String get cityOrAddress => 'شہر یا پتہ';

  @override
  String get noLocationSelected => 'کوئی مقام منتخب نہیں ہے';

  @override
  String locationSetTo(String cityName) {
    return 'مقام $cityName پر سیٹ ہو گیا۔ نماز اوقات تازہ ہو گئے۔';
  }

  @override
  String get locationUpdated =>
      'مقام اپ ڈیٹ ہو گیا اور نماز اوقات تازہ ہو گئے۔';

  @override
  String get unableToGetLocation => 'مقام حاصل نہیں ہو سکا۔ دستی تلاش آزمائیں۔';

  @override
  String get stepCalculationMethod => '2. حساب کا طریقہ';

  @override
  String get stepAsrMadhab => '3. عصر مذہب';

  @override
  String get stepFullAdhanPack => '4. مکمل اذان پیک';

  @override
  String get adhanPackNote =>
      'نوٹیفکیشن اذان 30 سیکنڈ پر مقرر رہتی ہے۔ یہ انتخاب نوٹیفکیشن پر ٹیپ کرنے پر مکمل اذان کے لیے استعمال ہوتا ہے۔';

  @override
  String get methodIsna => 'شمالی امریکہ (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'مسلم ورلڈ لیگ';

  @override
  String get methodTurkeyDiyanet => 'ترکیہ دیانت';

  @override
  String get methodEgyptian => 'مصری';

  @override
  String get methodKarachi => 'کراچی (UISC)';

  @override
  String get methodUmmAlQura => 'ام القریٰ (مکہ)';

  @override
  String get methodDubai => 'دبئی (خلیجی خطہ)';

  @override
  String get methodSingapore => 'سنگاپور / جنوب مشرقی ایشیا';

  @override
  String get methodTehran => 'تہران (ایران)';

  @override
  String get methodFranceUoif => 'فرانس (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'غیر حنفی';

  @override
  String get madhabHanafi => 'حنفی';

  @override
  String get asrMadhab => 'عصر مذہب';

  @override
  String get madhabNonHanafiHint => 'شافعی، مالکی، حنبلی';

  @override
  String get asrMadhabNote =>
      'حنفی میں عصر بعد میں شروع ہوتی ہے (جب سایہ چیز سے دگنا ہو)؛ دیگر مذاہب میں پہلے (سایہ = چیز کی لمبائی)۔ دیانت اور بیشتر دنیا غیر حنفی استعمال کرتی ہے۔';

  @override
  String get madhabHanafiConfirmTitle => 'حنفی عصر';

  @override
  String get madhabHanafiConfirmBody =>
      'حنفی مذہب میں عصر کا وقت دیگر مذاہب کے مقابلے میں تقریباً ایک گھنٹہ بعد شروع ہوتا ہے۔ دیانت سمیت بیشتر سرکاری اوقات معیاری (غیر حنفی) عصر استعمال کرتے ہیں، اس لیے حنفی منتخب کرنے پر آپ کی عصر اُن سے دیر سے نظر آئے گی۔ کیا آپ پھر بھی حنفی عصر استعمال کرنا چاہتے ہیں؟';

  @override
  String get madhabHanafiConfirmAccept => 'حنفی استعمال کریں';

  @override
  String get highLatitudeRule => 'بلند عرض البلد قاعدہ';

  @override
  String get highLatitudeRuleNote =>
      'صرف شمالی عرض البلد (مثلاً شمالی یورپ) میں گرمیوں میں فجر اور عشا کو متاثر کرتا ہے جہاں حقیقی شفق نہیں ہوتی۔ اگر آپ کی مقامی مسجد مختلف نہ ہو تو «خودکار» پر رہنے دیں۔';

  @override
  String get hlrAuto => 'خودکار (تجویز کردہ)';

  @override
  String get hlrAutoHint => 'آپ کے طریقے کے لیے بہترین قاعدہ';

  @override
  String get hlrAngle => 'زاویہ پر مبنی';

  @override
  String get hlrAngleHint => 'مختصر رات کے متناسب';

  @override
  String get hlrSeventh => 'رات کا ساتواں حصہ';

  @override
  String get hlrSeventhHint => 'رات کا مقررہ 1/7';

  @override
  String get hlrMidnight => 'نصف شب';

  @override
  String get hlrMidnightHint => 'غروب اور طلوع کے درمیان';

  @override
  String get hlrNearestDay => 'دیانت';

  @override
  String get hlrNearestDayHint => 'دیانت کا بلند عرض البلد تخمین';

  @override
  String get timeFormat => 'وقت کی شکل';

  @override
  String get tfSystem => 'خودکار (آلہ)';

  @override
  String get tfH12 => '12 گھنٹے (AM/PM)';

  @override
  String get tfH24 => '24 گھنٹے';

  @override
  String get advancedSettings => 'اعلیٰ ترتیبات';

  @override
  String get fineTuneTitle => 'باریک ترتیب (منٹ)';

  @override
  String get fineTuneNote =>
      'ہر وقت کو چند منٹ آگے پیچھے کر کے اپنی مقامی مسجد یا تقویم سے ملا لیں۔';

  @override
  String get scrollForAllTimes => 'تمام اوقات نیچے ہیں';

  @override
  String get location => 'مقام';

  @override
  String get calculation => 'حساب';

  @override
  String get notifications => 'اطلاعات';

  @override
  String get adhanAudio => 'اذان آڈیو';

  @override
  String get supportAndTrust => 'تعاون اور اعتماد';

  @override
  String get permissionNeeded => 'اجازت درکار ہے';

  @override
  String get pleaseAllowNotifications =>
      'براہ کرم آئی فون سیٹنگز میں اطلاعات کی اجازت دیں۔';

  @override
  String get fullAdhanOnNotificationTap => 'نوٹیفکیشن پر ٹیپ کرنے سے مکمل اذان';

  @override
  String get playDuaAfterAdhan => 'اذان کے بعد دعا سنائیں';

  @override
  String get lockScreenTimeline => 'لاک اسکرین نماز ٹائم لائن';

  @override
  String get whatsNewTitle => 'نیا کیا ہے';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'لاک اسکرین نماز ٹائم لائن: لاک اسکرین اور Dynamic Island پر اپنے دن کی نمازیں ایک نظر میں دیکھیں۔ آپ کسی بھی وقت ترتیبات ← لاک اسکرین نماز ٹائم لائن سے اسے بند کر سکتے ہیں۔';

  @override
  String get whatsNewLockStepTitle => 'لاک اسکرین پر';

  @override
  String get whatsNewLockStepBody =>
      'آپ کا نماز کا دن ایک نظر میں: موجودہ نماز، ٹائم لائن اور اگلی نماز تک لائیو الٹی گنتی۔ فون لاک ہونے پر بھی اپ ڈیٹ ہوتا ہے۔';

  @override
  String get whatsNewSettingsStepTitle => 'جب چاہیں بند کریں';

  @override
  String get whatsNewSettingsStepBody =>
      'اگر آپ لاک اسکرین پر یہ نہیں چاہتے تو سیٹنگز کھولیں اور «لاک اسکرین نماز ٹائم لائن» بند کر دیں۔';

  @override
  String get whatsNewNext => 'اگلا';

  @override
  String get whatsNewGotIt => 'سمجھ گیا';

  @override
  String adhanPackLabel(String packName) {
    return 'اذان پیک: $packName';
  }

  @override
  String get adhanPacks => 'اذان پیکس';

  @override
  String get downloadAdhanPack => 'اذان پیک ڈاؤن لوڈ کریں';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return '$packName آپ کے آلے پر ڈاؤن لوڈ ہو گا۔ جاری رکھیں؟';
  }

  @override
  String get downloadingAdhanPack => 'اذان پیک ڈاؤن لوڈ ہو رہا ہے...';

  @override
  String downloadFailed(String error) {
    return 'ڈاؤن لوڈ ناکام: $error';
  }

  @override
  String packDownloaded(String packName) {
    return '$packName ڈاؤن لوڈ ہو گیا۔';
  }

  @override
  String get sendFeedback => 'رائے بھیجیں';

  @override
  String get sendFeedbackSubtitle => 'ایک فوری فارم کھولیں';

  @override
  String get widgetSetup => 'ویجیٹ سیٹ اپ';

  @override
  String get widgetSetupSubtitle =>
      'لائیو ہوم اسکرین ویجیٹ کیسے شامل اور تازہ کریں۔';

  @override
  String get privacyNotes => 'رازداری کے نوٹس';

  @override
  String get privacyNotesSubtitle =>
      'پڑھیں کہ ڈیٹا آلے پر کیسے سنبھالا جاتا ہے۔';

  @override
  String get qurbTileTitle => 'قرب: ذکر و تسبیح';

  @override
  String get qurbTileSubtitle => 'ذکر اور تسبیح کے لیے ہماری دوسری ایپ';

  @override
  String get thankYouForUsing => 'ڈیجیٹل مینارہ استعمال کرنے کا شکریہ۔';

  @override
  String get appAlwaysFree => 'یہ ایپ ہمیشہ اشتہارات سے پاک اور مفت رہے گی۔';

  @override
  String get rateDigitalMinaret => 'ڈیجیٹل مینارہ کی درجہ بندی کریں';

  @override
  String get couldNotOpenLink => 'اس آلے پر لنک نہیں کھولا جا سکا۔';

  @override
  String couldNotPlayPreview(String error) {
    return 'اذان پیش نظارہ نہیں چلایا جا سکا: $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return 'اطلاعات مکمل طور پر شیڈول نہیں ہو سکیں: $error';
  }

  @override
  String couldNotContinue(String error) {
    return 'جاری نہیں رکھ سکے۔ براہ کرم دوبارہ کوشش کریں۔ ($error)';
  }

  @override
  String get hadithOfTheDay => 'آج کی حدیث';

  @override
  String get ramadanDua => 'رمضان کی دعا';

  @override
  String get verseFromQuran => 'قرآن کی آیت';

  @override
  String get hadithBody =>
      'تمہارے پاس رمضان کا مہینہ آیا ہے، ایک بابرکت مہینہ جس میں اللہ نے تم پر روزہ فرض کیا ہے۔ (نسائی)';

  @override
  String get duaBody =>
      'اے اللہ، میں تجھ سے تیری محبت مانگتا ہوں، اور ان کی محبت جو تجھ سے محبت کرتے ہیں، اور وہ اعمال جو مجھے تیری محبت کے قریب کریں۔';

  @override
  String get verseBody =>
      'اے ایمان والو، تم پر روزے فرض کیے گئے ہیں جیسا کہ تم سے پہلے لوگوں پر فرض کیے گئے تھے تاکہ تم تقویٰ اختیار کرو۔ (البقرہ 2:183)';

  @override
  String get purchaseDidNotComplete => 'خریداری مکمل نہیں ہوئی۔';

  @override
  String get thankYou => 'شکریہ';

  @override
  String get feedbackSubject => 'ڈیجیٹل مینارہ کے لیے رائے';

  @override
  String get mailCouldNotBeOpened => 'میل ایپ نہیں کھولی جا سکی۔';

  @override
  String get openMailApp => 'میل ایپ کھولیں';

  @override
  String get subject => 'موضوع';

  @override
  String get yourFeedback => 'آپ کی رائے';

  @override
  String get feedbackHint =>
      'یہ آپ کی ڈیفالٹ میل ایپ پہلے سے بھرے فیلڈز کے ساتھ کھولتا ہے۔';

  @override
  String get privacyNoAccountRequired => 'کسی اکاؤنٹ کی ضرورت نہیں';

  @override
  String get privacyNoAccountBody =>
      'آپ بغیر اکاؤنٹ بنائے یا ذاتی معلومات شیئر کیے ایپ استعمال کر سکتے ہیں۔';

  @override
  String get privacyLocationOnDevice => 'مقام آلے پر رہتا ہے';

  @override
  String get privacyLocationBody =>
      'مقام صرف نماز اوقات کے حساب کے لیے استعمال ہوتا ہے اور آپ کے فون پر مقامی طور پر محفوظ رہتا ہے۔';

  @override
  String get privacyNoAds => 'نہ اشتہارات، نہ ٹریکرز';

  @override
  String get privacyNoAdsBody =>
      'ایپ میں کوئی اشتہاری SDK نہیں ہے اور بطور ڈیفالٹ کوئی تجزیاتی ٹریکنگ نہیں ہے۔';

  @override
  String get privacyNotificationsLocal => 'اطلاعات مقامی ہیں';

  @override
  String get privacyNotificationsBody =>
      'نماز کی اطلاعات براہ راست آلے پر شیڈول اور متحرک ہوتی ہیں۔';

  @override
  String get privacyFeedbackOptIn => 'رائے اختیاری ہے';

  @override
  String get privacyFeedbackBody =>
      'اگر آپ رائے پر ٹیپ کریں تو آپ کی ڈیفالٹ میل ایپ کھلتی ہے۔ خودکار طور پر کچھ نہیں بھیجا جاتا۔';

  @override
  String get widgetSetupTitle => 'ویجیٹ سیٹ اپ';

  @override
  String get widgetLiveTitle => 'لائیو ویجیٹ';

  @override
  String get widgetLiveBody =>
      'ویجیٹ موجودہ نماز، اگلی نماز اور باقی وقت دکھاتا ہے۔ ایپ نماز اوقات کا حساب/ہم آہنگی کرنے پر ڈیٹا اپ ڈیٹ ہوتا ہے، اور ٹائم لائن ہر منٹ تازہ ہوتی ہے۔';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'ہوم اسکرین پر دیر تک دبائیں > + > Digital Minaret > سائز منتخب کریں > ویجیٹ شامل کریں۔\nاگر اپ ڈیٹ کے بعد ظاہر نہ ہو: ویجیٹ ہٹائیں، ایپ ایک بار کھولیں، پھر دوبارہ شامل کریں۔';

  @override
  String get widgetAndroidTitle => 'Android';

  @override
  String get widgetAndroidBody =>
      'ہوم اسکرین پر دیر تک دبائیں > ویجیٹس > Digital Minaret۔\nاگر پرانا ہو: ویجیٹ ہٹا کر دوبارہ شامل کریں اور تازہ اوقات بھیجنے کے لیے ایپ ایک بار کھولیں۔';

  @override
  String get widgetTypographyTitle => 'ٹائپوگرافی';

  @override
  String get widgetTypographyBody =>
      'ویجیٹ ٹائپوگرافی iOS اور Android دونوں پر ایپ کے انداز (Cinzel + Manrope) سے ہم آہنگ ہے۔';

  @override
  String get language => 'زبان';

  @override
  String get hijriMuharram => 'محرم';

  @override
  String get hijriSafar => 'صفر';

  @override
  String get hijriRabiAwwal => 'ربیع الاول';

  @override
  String get hijriRabiThani => 'ربیع الثانی';

  @override
  String get hijriJumadaAwwal => 'جمادی الاول';

  @override
  String get hijriJumadaThani => 'جمادی الثانی';

  @override
  String get hijriRajab => 'رجب';

  @override
  String get hijriShaaban => 'شعبان';

  @override
  String get hijriRamadan => 'رمضان';

  @override
  String get hijriShawwal => 'شوال';

  @override
  String get hijriDhuAlQadah => 'ذوالقعدہ';

  @override
  String get hijriDhuAlHijjah => 'ذوالحجہ';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return '$day $month $year ہجری';
  }

  @override
  String get eidAlFitr => 'نماز عید الفطر';

  @override
  String get eidAlAdha => 'نماز عید الاضحی';

  @override
  String get qibla => 'قبلہ';

  @override
  String get towardsTheQibla => 'قبلے کی سمت';

  @override
  String get compassNotAvailable => 'اس آلے پر قطب نما سینسر دستیاب نہیں ہے۔';

  @override
  String get locationRequiredForQibla =>
      'قبلے کی سمت معلوم کرنے کے لیے مقام درکار ہے۔';

  @override
  String get paTitle => 'نمازی الارم';

  @override
  String get paHowItWorks => 'الارم کیسے کام کرتا ہے؟';

  @override
  String get paTahajjudAlarm => 'تہجد الارم';

  @override
  String get paSabahAlarm => 'صبح کا الارم';

  @override
  String get paPresetLastThird => 'رات کا آخری تہائی حصہ';

  @override
  String get paPresetLastThirdSubtitle => 'بیدار ہونے کا تجویز کردہ وقت';

  @override
  String get paPresetLastSixth => 'رات کا آخری چھٹا حصہ';

  @override
  String get paPresetLastSixthSubtitle => 'مختصر تہجد / آخری بیداری';

  @override
  String get paBadgeMostVirtuous => 'سب سے افضل وقت';

  @override
  String get paCustomTime => 'اپنی مرضی کا وقت';

  @override
  String paRangeBetween(String start, String end) {
    return '$start اور $end کے درمیان';
  }

  @override
  String get paSelect => 'منتخب کریں';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return 'طلوعِ آفتاب $shuruq · آخری وقت $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return 'طلوعِ آفتاب سے $minutes منٹ پہلے';
  }

  @override
  String paMinutesBeforeFajr(int minutes) {
    return 'فجر سے $minutes منٹ پہلے';
  }

  @override
  String paTahajjudFajrInfo(String fajr) {
    return 'فجر $fajr';
  }

  @override
  String get paSaved => 'آپ کی الارم کی ترتیبات محفوظ ہو گئیں۔';

  @override
  String get paSave => 'محفوظ کریں';

  @override
  String paClampedNotice(String time) {
    return 'آپ کا وقت مجاز حد میں ایڈجسٹ کر دیا گیا: $time';
  }

  @override
  String get paTooShortTahajjud =>
      'یہ رات اتنی مختصر ہے کہ اپنی مرضی کا تہجد وقت مقرر نہیں کیا جا سکتا۔';

  @override
  String get paTooShortSabah =>
      'فجر اور طلوعِ آفتاب کے درمیان اتنا وقفہ نہیں کہ اپنی مرضی کا وقت رکھا جا سکے۔';

  @override
  String get paNeedLocation =>
      'پہلے اپنا مقام مقرر کریں، پھر آپ الارم لگا سکتے ہیں۔';

  @override
  String get paGuideTitle => 'الارم گائیڈ';

  @override
  String get paGuideIntro =>
      'رات شام کی اذان سے فجر کی اذان تک ہوتی ہے اور حصوں میں تقسیم ہے۔ الارم آپ کو درست حصے میں جگاتا ہے۔';

  @override
  String get paNightJourney => 'رات کا سفر';

  @override
  String get paMarkerEvening => 'شام';

  @override
  String get paMarkerFajr => 'فجر';

  @override
  String get paGuideAlarmTeaser =>
      'اسنوز، چلنے کا عمل، ہنگامی الرٹ اور فجر کی منتقلی';

  @override
  String get paAlarmBlock1Heading => 'چل کر بند کریں';

  @override
  String get paAlarmBlock1Body =>
      'الارم بند کرنے کے لیے آپ کو واقعی اٹھ کر چند قدم چلنا ہوں گے۔ صرف ہلانا یا اسکرین کھولنا کافی نہیں۔ یہ ماڈیول صرف اس بات کی تصدیق کرتا ہے کہ آپ اٹھ گئے ہیں؛ یہ نماز کا پتا نہیں لگاتا۔';

  @override
  String get paAlarmBlock2Heading => 'ذہین اسنوز';

  @override
  String get paAlarmBlock2Body =>
      'جیسے جیسے وقت کم ہوتا ہے، اسنوز کا وقفہ کم ہوتا جاتا ہے؛ تین بار اسنوز کے بعد یہ صرف ایک منٹ کے وقفے سے بجتا ہے۔ آخری 10 منٹ میں اسنوز مکمل طور پر بند ہو جاتا ہے۔';

  @override
  String get paAlarmBlock3Heading => 'ہنگامی الرٹ';

  @override
  String get paAlarmBlock3Body =>
      'جب آخری منٹ آ جائیں اور آپ اب بھی بستر میں ہوں، تو الارم اپنی بلند ترین سطح تک پہنچ جاتا ہے اور آپ کو ایسے انداز میں خبردار کرتا ہے جسے آپ نظرانداز نہیں کر سکتے۔';

  @override
  String get paAlarmBlock4Heading => 'فجر کی منتقلی';

  @override
  String get paAlarmBlock4Body =>
      'جب فجر شروع ہوتی ہے تو تہجد کا دور مکمل ہو جاتا ہے اور کنٹرول صبح کے الارم کو منتقل ہو جاتا ہے۔';

  @override
  String get paRingTahajjudHeadline => 'تہجد کا وقت';

  @override
  String get paRingSabahHeadline => 'نمازِ فجر';

  @override
  String paRingTimeToFajr(String time) {
    return 'فجر میں باقی وقت: $time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return 'طلوعِ آفتاب میں باقی وقت: $time';
  }

  @override
  String get paRingEmergency =>
      'فوری: وقت ختم ہو رہا ہے اور آپ اب بھی بستر میں ہیں!';

  @override
  String get paRingWalkToStop => 'الارم بند کرنے کے لیے چلیں';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total قدم';
  }

  @override
  String get paRingNotShake => 'صرف ہلانا یا اسکرین کھولنا کافی نہیں۔';

  @override
  String get paRingSnooze => 'اسنوز';

  @override
  String get paRingSnoozeShort => 'اسنوز (1 منٹ)';

  @override
  String get paRingSnoozeOff => 'اسنوز بند';

  @override
  String get paRingSnoozeDenied =>
      'وقت کم ہے — اسنوز بند ہے۔ براہِ کرم اٹھ کر چلیں۔';

  @override
  String get paNotifChannelDesc => 'تہجد اور نمازِ فجر کے الارم';

  @override
  String get paNotifTahajjudBody =>
      'اٹھیں — نمازِ شب کا وقت ہے۔ بند کرنے کے لیے چلیں۔';

  @override
  String get paNotifSabahBody =>
      'طلوعِ آفتاب قریب ہے۔ نمازِ فجر کے لیے اٹھیں؛ بند کرنے کے لیے چلیں۔';

  @override
  String get paMissedTahajjud =>
      'آپ سے تہجد رہ گئی — اب آپ فجر کے لیے بیدار ہیں۔';

  @override
  String get paSettingsSubtitle =>
      'ایک الارم جو آپ کو تہجد اور فجر کے لیے بستر سے اٹھا دے';

  @override
  String get paSettingsHowItWorksSubtitle =>
      'رات کی تقسیم، چلنے کا عمل اور فجر کی منتقلی';

  @override
  String get paRepeat => 'تکرار';

  @override
  String get paEveryDay => 'ہر دن';

  @override
  String get paRequireWalk => 'چل کر بند کریں';

  @override
  String get paRequireWalkSubtitle => 'چند قدم چل کر بستر سے اٹھیں';

  @override
  String get paRingDismiss => 'بند کریں';

  @override
  String get paDemoTitle => 'الارم آزمائیں';

  @override
  String get paDemoSubtitle =>
      'یہ جانچنے کے لیے کہ یہ اس ڈیوائس پر کام کرتا ہے، ایک بار کا الارم سیٹ کریں';

  @override
  String get paDemoIn10s => '10 سیکنڈ بعد';

  @override
  String get paDemoIn1m => '1 منٹ بعد';

  @override
  String get paDemoScheduled =>
      'ٹیسٹ الارم سیٹ ہو گیا۔ اسکرین لاک کریں — یہ تھوڑی دیر میں بجے گا۔';

  @override
  String get paAlarmSound => 'الارم کی آواز';

  @override
  String get paSoundClassic => 'کلاسک';

  @override
  String get paSoundChime => 'گھنٹی';

  @override
  String get paSoundPulse => 'نبض';

  @override
  String get paSoundMarimba => 'ماریمبا';

  @override
  String get paSoundDigital => 'ڈیجیٹل';

  @override
  String get paSoundKalimba => 'کالمبا';

  @override
  String get paSoundHarp => 'ہارپ';

  @override
  String get paSoundBirdsong => 'پرندوں کی چہچہاہٹ';

  @override
  String get paSoundGentle => 'نرم بیداری';

  @override
  String get paSoundRipple => 'لہر';

  @override
  String get paSoundLoud => 'تیز';

  @override
  String get paGaitUnavailable => 'قدم معلوم نہیں ہو رہے — دستی بند کریں';

  @override
  String get premium => 'پریمیم';

  @override
  String get premiumSubtitle =>
      'ایپ کی مدد کریں — تمام خصوصیات سب کے لیے مفت رہیں گی۔';

  @override
  String get premiumExplanation =>
      'Digital Minaret مکمل طور پر مفت ہے: نہ اشتہارات، نہ مقفل خصوصیات — اور یہ ایسا ہی رہے گا۔ پریمیم کچھ بھی نہیں کھولتا۔ آپ کی رکنیت سرور، دیکھ بھال اور ترقی کے اخراجات میں مدد دیتی ہے — اور شکریے کے طور پر آپ کو معاون بیج ملتا ہے۔';

  @override
  String premiumPerYear(String price) {
    return '$price / سال';
  }

  @override
  String get premiumJoin => 'پریمیم میں شامل ہوں';

  @override
  String get premiumActiveTitle => 'آپ ایک معاون ہیں';

  @override
  String get premiumActiveMessage =>
      'Digital Minaret کی حمایت کا شکریہ۔ آپ کا تعاون سرور اور ترقی کے اخراجات پورے کرتا ہے اور ایپ کو سب کے لیے مفت رکھتا ہے۔';

  @override
  String get supporterBadge => 'معاون';

  @override
  String get restorePurchases => 'خریداریاں بحال کریں';

  @override
  String get restoreDone => 'آپ کی خریداریاں بحال کر دی گئیں۔';

  @override
  String get restoreNone => 'کوئی سابقہ خریداری نہیں ملی۔';

  @override
  String get manageSubscription => 'رکنیت کا نظم کریں';

  @override
  String get premiumUnavailable =>
      'پریمیم فی الحال دستیاب نہیں ہے۔ بعد میں دوبارہ کوشش کریں۔';

  @override
  String get premiumLegal =>
      'ہر سال تجدید ہوتی ہے۔ اسٹور اکاؤنٹ کی ترتیبات سے کسی بھی وقت منسوخ کر سکتے ہیں۔';

  @override
  String get termsOfUse => 'استعمال کی شرائط (EULA)';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get rateCardBody =>
      'Digital Minaret مفت ہے اور اس میں اشتہارات نہیں ہیں۔ اسٹور پر آپ کے چند الفاظ دوسروں کو اسے تلاش کرنے میں مدد دیتے ہیں۔';

  @override
  String get rateCardButton => 'جائزہ لکھیں';

  @override
  String get premiumPromptBody =>
      'Digital Minaret مکمل طور پر مفت ہے اور ہمیشہ رہے گا — پریمیم کوئی نئی خصوصیت نہیں کھولتا۔ اگر آپ سرور، دیکھ بھال اور اس جیسی مفید ایپس کی ترقی میں مدد کرنا چاہیں تو پریمیم معاون بننا ایک چھوٹا اور اختیاری طریقہ ہے۔ کوئی دباؤ نہیں — ایپ استعمال کرنے کا شکریہ۔';

  @override
  String get premiumPromptCta => 'پریمیم دیکھیں';

  @override
  String get paPrayerTimesAlarm => 'نماز کے اوقات کے الارم';

  @override
  String get paPrayerTimesAlarmSubtitle =>
      'اختیاری: منتخب نمازوں پر ایک سادہ الارم، چلنے کی ضرورت نہیں۔';

  @override
  String get paPrayerAlarmLead => 'بجنے کا وقت';

  @override
  String get paPrayerAlarmOnTime => 'وقت پر';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return '$minutes منٹ پہلے';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return '$prayer کا وقت';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayer میں $minutes منٹ';
  }

  @override
  String get paAlarmKitDenied =>
      'محفوظ ہو گیا۔ خاموش موڈ میں بجنے کے لیے سیٹنگز میں Digital Minaret کو الارم کی اجازت دیں۔';

  @override
  String get paEdit => 'ترمیم';

  @override
  String get paAutoSave => 'تبدیلیاں خود بخود محفوظ ہو جاتی ہیں';

  @override
  String get paNoPrayersPicked => 'کوئی نماز منتخب نہیں';

  @override
  String get paRingDhikrToStop => 'بند کرنے کے لیے ذکر کریں';

  @override
  String get paDhikrTapHint => 'ہر بار ذکر کہتے ہوئے اسکرین چھوئیں';

  @override
  String paDhikrPace(int count) {
    return 'جلدی نہیں · ہر 10 سیکنڈ میں زیادہ سے زیادہ $count';
  }

  @override
  String get paDhikrTooFast =>
      'بہت تیز، گنتی صفر سے شروع ہو گئی۔ ہر بار چھوتے ہوئے ذکر کہیں۔';

  @override
  String get paDhikrDoneTitle => 'اللہ قبول فرمائے';

  @override
  String get paDhikrDoneBody => 'الارم بند ہو گیا۔ نماز مبارک ہو۔';

  @override
  String get paDhikrQurbTitle => 'یہ کاؤنٹر Qurb سے ہے';

  @override
  String get paDhikrQurbBody => 'روزانہ اذکار اور اہداف کے لیے Qurb آزمائیں۔';

  @override
  String get paDhikrQurbButton => 'حاصل کریں';

  @override
  String get paDhikrClose => 'بند کریں';

  @override
  String get paMissionTitle => 'الارم کیسے بند ہو؟';

  @override
  String get paMissionNone => 'عام';

  @override
  String get paMissionNoneSub => 'چھو کر بند کریں، اسنوز کے ساتھ';

  @override
  String get paMissionWalk => 'چلنا';

  @override
  String get paMissionDhikr => 'ذکر';

  @override
  String get paMissionDhikrSub => 'ہر بار ایک بے ترتیب ذکر گنیں (33 تا 129)';

  @override
  String get paMissionSink => 'سنک';

  @override
  String get paMissionSinkSub => 'بہتے پانی کے ساتھ اپنے سنک کی تصویر';

  @override
  String get paMissionSoon => 'جلد آ رہا ہے';

  @override
  String get paDhikrMeaning1 =>
      'اللہ پاک ہے اپنی حمد کے ساتھ، اللہ پاک ہے جو عظمت والا ہے۔';

  @override
  String get paDhikrMeaning2 =>
      'تیرے سوا کوئی معبود نہیں، تو پاک ہے؛ بے شک میں ظالموں میں سے تھا۔ (الانبیاء 87)';

  @override
  String get paDhikrMeaning3 => 'اللہ کے سوا کوئی معبود نہیں۔';

  @override
  String get paDhikrMeaning4 => 'اے اللہ، ہمارے سردار محمد پر درود بھیج۔';

  @override
  String get paDhikrMeaning5 => 'میں اللہ سے مغفرت مانگتا ہوں۔';

  @override
  String get paDhikrMeaning6 => 'اللہ ہر عیب سے پاک ہے۔';

  @override
  String get paDhikrMeaning7 => 'تمام تعریفیں اللہ کے لیے ہیں۔';

  @override
  String get paDhikrMeaning8 => 'اللہ سب سے بڑا ہے۔';

  @override
  String get paDhikrMeaning9 => 'اے لطف و کرم والے اللہ۔';

  @override
  String get paDhikrMeaning10 => 'نماز نیند سے بہتر ہے۔';

  @override
  String get paSuggestCardTitle =>
      'کیا نماز کے لیے اٹھنے کا آپ کے پاس کوئی طریقہ ہے؟';

  @override
  String get paSuggestCardBody =>
      'تجویز کریں؛ بہترین خیالات الارم بند کرنے کے نئے طریقے بن سکتے ہیں۔';

  @override
  String get paSuggestTitle => 'طریقہ تجویز کریں';

  @override
  String get paSuggestIntro =>
      'نماز کے لیے اٹھنے میں آپ کی کیا چیز مدد کرتی ہے؟ ہمیں بتائیں۔ جو خیالات بہت سے لوگوں کے کام آئیں وہ الارم بند کرنے کے نئے طریقے بن سکتے ہیں۔';

  @override
  String get paSuggestKindLabel => 'کس قسم کا طریقہ؟';

  @override
  String get paSuggestKindTask => 'کوئی کام';

  @override
  String get paSuggestKindSound => 'کوئی آواز';

  @override
  String get paSuggestKindHabit => 'کوئی عادت';

  @override
  String get paSuggestKindOther => 'دیگر';

  @override
  String get paSuggestMethodLabel => 'آپ کا طریقہ ایک جملے میں';

  @override
  String get paSuggestMethodHint => 'مثلاً: الارم بند کرنے سے پہلے وضو کرنا';

  @override
  String get paSuggestDetailsLabel => 'یہ کیسے کام کرتا ہے؟ (اختیاری)';

  @override
  String get paSuggestNameLabel => 'آپ کا نام (اختیاری)';

  @override
  String get paSuggestSend => 'بھیجنے کے لیے ای میل کھولیں';

  @override
  String get paSuggestNote =>
      'آپ کی ای میل ایپ سب کچھ بھرا ہوا کھلے گی؛ بس بھیجیں دبائیں۔';

  @override
  String get paRingSinkToStop => 'بند کرنے کے لیے سنک پر جائیں';

  @override
  String get paSinkSetupTitle => 'آپ کا سنک';

  @override
  String get paSinkSetupIntro =>
      'جس سنک پر آپ وضو کرتے ہیں اس کی 3 تصویریں لیں۔ الارم بجنے پر آپ اسے دوبارہ تصویر میں لیں گے اور پانی کھولیں گے۔';

  @override
  String get paSinkShot1 => 'روشنی جلتی ہوئی، سامنے سے';

  @override
  String get paSinkShot2 => 'ایک قدم ایک طرف سے';

  @override
  String get paSinkShot3 => 'مدھم روشنی میں، رات کی طرح';

  @override
  String get paSinkTapToShoot => 'تصویر کے لیے تھپتھپائیں';

  @override
  String get paSinkPrivacy =>
      'نل اور بیسن تصویر میں رہیں۔ تصویریں آپ کے فون سے باہر نہیں جاتیں۔';

  @override
  String get paSinkSave => 'محفوظ کریں';

  @override
  String get paSinkChange => 'سنک کی تصویریں · تبدیل کریں';

  @override
  String get paSinkTryTitle => 'الارم سے پہلے آزمائیں';

  @override
  String get paSinkTryPhoto => 'تصویر آزمائیں';

  @override
  String get paSinkTryWater => 'پانی کی آواز آزمائیں';

  @override
  String get paSinkTryMatch => 'یہ آپ کا سنک ہے';

  @override
  String get paSinkTryNoMatch => 'یہ آپ کے سنک جیسا نہیں لگتا';

  @override
  String paSinkScore(String score, String limit) {
    return 'فرق $score · حد $limit';
  }

  @override
  String paSinkWaterLevel(int percent) {
    return 'پانی کی آواز: $percent%';
  }

  @override
  String get paSinkCameraDenied =>
      'کیمرے کی اجازت بند ہے۔ اسے ترتیبات › Digital Minaret میں کھولیں۔';

  @override
  String get paSinkMicDenied =>
      'مائیکروفون کی اجازت بند ہے، اس لیے پانی سنائی نہیں دے سکتا۔ اسے ترتیبات › Digital Minaret میں کھولیں۔';

  @override
  String get paSinkNotSetUp =>
      'سنک کی تصویریں نہیں ہیں، اس لیے یہ الارم چھونے سے بند ہوگا۔';

  @override
  String paSinkStep(int n) {
    return 'مرحلہ $n از 2';
  }

  @override
  String get paSinkGoTitle => 'سنک پر جائیں اور پانی کھولیں';

  @override
  String get paSinkGoBody => 'پھر محفوظ تصویروں کے زاویے سے سنک کی تصویر لیں۔';

  @override
  String get paSinkOpenCamera => 'کیمرا کھولیں';

  @override
  String get paSinkChecking => 'جانچ ہو رہی ہے…';

  @override
  String get paSinkNoMatch =>
      'یہ آپ کے سنک جیسا نہیں لگتا۔ محفوظ تصویروں کے زاویے سے دوبارہ کوشش کریں۔';

  @override
  String get paSinkSkipPhoto =>
      'تصویر کام نہیں کر رہی؟ پانی والے مرحلے پر جائیں';

  @override
  String get paSinkRecognized => 'سنک پہچان لیا گیا';

  @override
  String get paSinkListening => 'بہتے پانی کی آواز سنی جا رہی ہے…';

  @override
  String get paSinkListeningBody =>
      'فون کو نل کے قریب رکھیں۔ سنتے وقت الارم خاموش رہتا ہے۔';

  @override
  String get paSinkNoWater => 'پانی کی آواز نہیں سنی۔ نل تھوڑا اور کھولیں۔';

  @override
  String get paSinkListenAgain => 'دوبارہ سنیں';

  @override
  String get paSinkDoneTitle => 'پانی بہہ رہا ہے';

  @override
  String get paSinkDoneBody =>
      'الارم بند ہو گیا۔ وضو کریں؛ نماز آپ کی منتظر ہے۔';

  @override
  String get homeLayout => 'ہوم اسکرین';

  @override
  String get homeLayoutPickerTitle => 'اپنی ہوم اسکرین منتخب کریں';

  @override
  String get homeLayoutNextFocus => 'پہلے اگلی نماز';

  @override
  String get homeLayoutNextFocusDesc => 'اگلی نماز بڑی، موجودہ وقت اوپر چھوٹا۔';

  @override
  String get homeLayoutCurrentFocus => 'پہلے موجودہ وقت';

  @override
  String get homeLayoutCurrentFocusDesc =>
      'موجودہ وقت بڑا، اگلی نماز نیچے چھوٹی۔';

  @override
  String get homeLayoutClassic => 'کلاسک';

  @override
  String get homeLayoutClassicDesc =>
      'اصل ڈیزائن: موجودہ وقت بڑا، اگلی نماز ایک سطر میں۔';

  @override
  String get homeLayoutAllTimes => 'تمام اوقات ایک ساتھ';

  @override
  String get homeLayoutAllTimesDesc =>
      'نماز کے تمام اوقات ایک اسکرین پر، اسکرول کے بغیر۔';

  @override
  String get homeLayoutSelected => 'منتخب';

  @override
  String get homeLayoutUse => 'یہ ڈیزائن استعمال کریں';

  @override
  String get homeLayoutSwipeHint => 'مزید ڈیزائنوں کے لیے سوائپ کریں';

  @override
  String get homeLayoutDay => 'دن';

  @override
  String get homeLayoutNight => 'رات';

  @override
  String get settingOn => 'آن';

  @override
  String get settingOff => 'آف';

  @override
  String get holyDayThreeMonths => 'تین مقدس مہینوں کا آغاز';

  @override
  String get holyDayRegaib => 'لیلۃ الرغائب';

  @override
  String get holyDayMirac => 'شبِ معراج';

  @override
  String get holyDayBerat => 'شبِ برات';

  @override
  String get holyDayRamadanStart => 'رمضان کا پہلا دن';

  @override
  String get holyDayKadir => 'شبِ قدر';

  @override
  String get holyDayEidFitr => 'عید الفطر';

  @override
  String get holyDayEidAdha => 'عید الاضحیٰ';

  @override
  String get holyDayHijriNewYear => 'اسلامی نیا سال';

  @override
  String get holyDayAshura => 'یومِ عاشور';

  @override
  String get holyDayMevlid => 'میلاد النبی';

  @override
  String holyDayNightOf(String date) {
    return '$date، رات';
  }

  @override
  String get holyDayGreetKandil => 'آپ کو یہ رات مبارک ہو';

  @override
  String get holyDayGreetKadir => 'آپ کو شبِ قدر مبارک ہو';

  @override
  String get holyDayGreetRamadan => 'رمضان مبارک';

  @override
  String get holyDayGreetEid => 'عید مبارک';

  @override
  String get holyDayGreetNewYear => 'نیا ہجری سال مبارک';

  @override
  String get holyDayGreetAshura => 'یومِ عاشور مبارک';

  @override
  String get holyDayGreetThreeMonths => 'تینوں مہینے مبارک ہوں';

  @override
  String get holyDayBodyNight =>
      'آج رات اپنے لیے چند منٹ نکالیں: چند رکعت نماز، دل سے دعا، تھوڑا سا غور و فکر۔';

  @override
  String get holyDayBodyDay =>
      'آج اپنے دل کو چند منٹ دیں: چند رکعت نماز، دل سے دعا، تھوڑا سا غور و فکر۔';

  @override
  String get holyDayThreeMonthsBegan =>
      'آج تین مقدس مہینے شروع ہو گئے: رجب، شعبان اور رمضان۔';

  @override
  String get holyDayContinue => 'جاری رکھیں';

  @override
  String get holyDaySetNightAlarm => 'آج رات کے لیے الارم لگائیں';

  @override
  String holyDayNotifTonight(String name) {
    return 'آج رات: $name';
  }

  @override
  String get imsakiyeTitle => 'امساکیہ';

  @override
  String imsakiyeRamadanYear(int year) {
    return 'رمضان $year';
  }

  @override
  String imsakiyeDayOf(int day) {
    return 'رمضان کا $dayواں دن';
  }

  @override
  String get imsakiyeUntilImsak => 'امساک تک';

  @override
  String get imsakiyeUntilIftar => 'افطار تک';

  @override
  String imsakiyeUntilRamadan(int days) {
    return 'رمضان میں $days دن';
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
  String get imsakiyeColDay => 'دن';

  @override
  String get imsakiyeAccepted => 'اللہ آپ کے روزے قبول فرمائے';

  @override
  String get sahurAlarmTitle => 'سحری الارم';

  @override
  String get sahurAlarmSubtitle => 'رمضان کی ہر رات امساک سے پہلے بجتا ہے۔';

  @override
  String sahurAlarmNext(String when) {
    return 'اگلا: $when';
  }

  @override
  String get sahurLeadTitle => 'امساک سے کتنا پہلے؟';

  @override
  String sahurLeadMinutes(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get sahurRingHeadline => 'سحری کا وقت';

  @override
  String sahurRingTimeToImsak(String time) {
    return 'امساک تک: $time';
  }

  @override
  String get sahurNotifBody => 'سحری کے لیے اٹھنے کا وقت ہے۔';

  @override
  String kadirInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'شبِ قدر میں $days دن',
      one: 'شبِ قدر کل رات',
    );
    return '$_temp0';
  }

  @override
  String holyDayNotifTomorrow(String name) {
    return 'کل: $name';
  }

  @override
  String holyDayNotifInDays(String name, int days) {
    return '$days دن بعد: $name';
  }
}
