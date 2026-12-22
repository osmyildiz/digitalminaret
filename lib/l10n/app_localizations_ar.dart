// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'المئذنة الرقمية';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerJumuah => 'الجمعة';

  @override
  String get prayerIftar => 'الإفطار';

  @override
  String get prayerSuhoor => 'السحور';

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
  String get suhoorEnds => 'ينتهي السحور';

  @override
  String get iftarTime => 'وقت الإفطار';

  @override
  String get upNext => 'الوقت التالي';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get nowLabel => 'الآن';

  @override
  String timeRemaining(String time) {
    return 'بعد $time';
  }

  @override
  String get unknown => 'غير معروف';

  @override
  String get welcome => 'مرحباً';

  @override
  String get welcomeSubtitle =>
      'حدّد الموقع وطريقة الحساب والمذهب للبدء بمواقيت صلاة دقيقة.';

  @override
  String get continueButton => 'متابعة';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get close => 'إغلاق';

  @override
  String get ok => 'حسناً';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get submit => 'إرسال';

  @override
  String get cancel => 'إلغاء';

  @override
  String get download => 'تحميل';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get stepLocation => '١. الموقع';

  @override
  String get useCurrentLocation => 'استخدام الموقع الحالي';

  @override
  String get locationPurpose =>
      'يُستخدم موقعك لحساب مواقيت الصلاة واتجاه القبلة. يمكنك أيضًا إدخال مدينتك بنفسك.';

  @override
  String get enterLocation => 'إدخال الموقع';

  @override
  String get searchLocation => 'البحث عن موقع';

  @override
  String get cityOrAddress => 'المدينة أو العنوان';

  @override
  String get noLocationSelected => 'لم يتم اختيار موقع';

  @override
  String locationSetTo(String cityName) {
    return 'تم تعيين الموقع إلى $cityName. تم تحديث مواقيت الصلاة.';
  }

  @override
  String get locationUpdated => 'تم تحديث الموقع ومواقيت الصلاة.';

  @override
  String get unableToGetLocation => 'تعذّر تحديد الموقع. جرّب البحث اليدوي.';

  @override
  String get stepCalculationMethod => '٢. طريقة الحساب';

  @override
  String get stepAsrMadhab => '٣. مذهب العصر';

  @override
  String get stepFullAdhanPack => '٤. حزمة الأذان الكاملة';

  @override
  String get adhanPackNote =>
      'يبقى أذان الإشعار ثابتاً عند ٣٠ ثانية. يُستخدم هذا الاختيار للأذان الكامل عند الضغط على الإشعار.';

  @override
  String get methodIsna => 'أمريكا الشمالية (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'رابطة العالم الإسلامي';

  @override
  String get methodTurkeyDiyanet => 'الشؤون الدينية التركية (ديانت)';

  @override
  String get methodEgyptian => 'الهيئة المصرية';

  @override
  String get methodKarachi => 'كراتشي (UISC)';

  @override
  String get methodUmmAlQura => 'أم القرى (مكة)';

  @override
  String get methodDubai => 'دبي (منطقة الخليج)';

  @override
  String get methodSingapore => 'سنغافورة / جنوب شرق آسيا';

  @override
  String get methodTehran => 'طهران (إيران)';

  @override
  String get methodFranceUoif => 'فرنسا (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'غير حنفي';

  @override
  String get madhabHanafi => 'حنفي';

  @override
  String get asrMadhab => 'مذهب العصر';

  @override
  String get madhabNonHanafiHint => 'الشافعي، المالكي، الحنبلي';

  @override
  String get asrMadhabNote =>
      'يبدأ العصر عند الحنفية متأخرًا (عندما يصير ظل الشيء مثليه)، وعند الجمهور أبكر (الظل = طول الشيء). الديانة ومعظم العالم يستخدمون غير الحنفي.';

  @override
  String get madhabHanafiConfirmTitle => 'العصر الحنفي';

  @override
  String get madhabHanafiConfirmBody =>
      'في المذهب الحنفي يبدأ وقت العصر متأخرًا بنحو ساعة عن بقية المذاهب. ومعظم التقاويم الرسمية — بما فيها الديانة — تستخدم العصر القياسي (غير الحنفي)، لذا سيظهر العصر لديك متأخرًا عنها إن اخترت الحنفي. هل تريد استخدام العصر الحنفي؟';

  @override
  String get madhabHanafiConfirmAccept => 'استخدم الحنفي';

  @override
  String get highLatitudeRule => 'قاعدة خطوط العرض العالية';

  @override
  String get highLatitudeRuleNote =>
      'تؤثر فقط على الفجر والعشاء صيفًا في خطوط العرض الشمالية (مثل شمال أوروبا) حيث قد لا يحدث الشفق الحقيقي. اتركها على «تلقائي» إلا إذا اختلف مسجدك المحلي.';

  @override
  String get hlrAuto => 'تلقائي (مُوصى به)';

  @override
  String get hlrAutoHint => 'أفضل قاعدة لطريقتك';

  @override
  String get hlrAngle => 'حسب الزاوية';

  @override
  String get hlrAngleHint => 'تناسبيًا مع الليل القصير';

  @override
  String get hlrSeventh => 'سُبع الليل';

  @override
  String get hlrSeventhHint => 'سُبع الليل الثابت';

  @override
  String get hlrMidnight => 'منتصف الليل';

  @override
  String get hlrMidnightHint => 'منتصف ما بين الغروب والشروق';

  @override
  String get hlrNearestDay => 'الديانة';

  @override
  String get hlrNearestDayHint => 'تقدير الديانة لخطوط العرض العالية';

  @override
  String get timeFormat => 'صيغة الوقت';

  @override
  String get tfSystem => 'تلقائي (الجهاز)';

  @override
  String get tfH12 => '12 ساعة (ص/م)';

  @override
  String get tfH24 => '24 ساعة';

  @override
  String get advancedSettings => 'إعدادات متقدمة';

  @override
  String get fineTuneTitle => 'ضبط دقيق (دقائق)';

  @override
  String get fineTuneNote =>
      'حرّك أي وقت بضع دقائق ليطابق مسجدك المحلي أو تقويمك.';

  @override
  String get scrollForAllTimes => 'كل أوقات الصلاة بالأسفل';

  @override
  String get location => 'الموقع';

  @override
  String get calculation => 'الحساب';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get adhanAudio => 'صوت الأذان';

  @override
  String get supportAndTrust => 'الدعم والثقة';

  @override
  String get permissionNeeded => 'يلزم إذن';

  @override
  String get pleaseAllowNotifications =>
      'يرجى السماح بالإشعارات من إعدادات الجهاز.';

  @override
  String get fullAdhanOnNotificationTap =>
      'تشغيل الأذان الكامل عند الضغط على الإشعار';

  @override
  String get playDuaAfterAdhan => 'تشغيل الدعاء بعد الأذان';

  @override
  String get lockScreenTimeline => 'جدول الصلاة على شاشة القفل';

  @override
  String get whatsNewTitle => 'ما الجديد';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'جدول الصلاة على شاشة القفل: شاهد صلوات يومك في لمحة على شاشة القفل و Dynamic Island. يمكنك إيقافه في أي وقت من الإعدادات ← جدول الصلاة على شاشة القفل.';

  @override
  String get whatsNewLockStepTitle => 'على شاشة القفل';

  @override
  String get whatsNewLockStepBody =>
      'يومك مع الصلاة في لمحة: الصلاة الحالية والجدول وعدّ تنازلي حيّ للصلاة التالية، يتحدّث وهاتفك مقفل.';

  @override
  String get whatsNewSettingsStepTitle => 'أوقفه متى شئت';

  @override
  String get whatsNewSettingsStepBody =>
      'إن لم ترغب في ظهوره على شاشة القفل، افتح الإعدادات وأوقف «جدول الصلاة على شاشة القفل».';

  @override
  String get whatsNewNext => 'التالي';

  @override
  String get whatsNewGotIt => 'حسناً';

  @override
  String adhanPackLabel(String packName) {
    return 'حزمة الأذان: $packName';
  }

  @override
  String get adhanPacks => 'حزم الأذان';

  @override
  String get downloadAdhanPack => 'تحميل حزمة الأذان';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return 'سيتم تحميل $packName على جهازك. هل تريد المتابعة؟';
  }

  @override
  String get downloadingAdhanPack => 'جارٍ تحميل حزمة الأذان...';

  @override
  String downloadFailed(String error) {
    return 'فشل التحميل: $error';
  }

  @override
  String packDownloaded(String packName) {
    return 'تم تحميل $packName.';
  }

  @override
  String get sendFeedback => 'إرسال ملاحظات';

  @override
  String get sendFeedbackSubtitle => 'افتح نموذجاً سريعاً';

  @override
  String get widgetSetup => 'إعداد الودجت';

  @override
  String get widgetSetupSubtitle => 'كيفية إضافة وتحديث ودجت الشاشة الرئيسية.';

  @override
  String get privacyNotes => 'ملاحظات الخصوصية';

  @override
  String get privacyNotesSubtitle => 'اقرأ كيفية معالجة البيانات على الجهاز.';

  @override
  String get qurbTileTitle => 'قُرب: الذكر والتسبيح';

  @override
  String get qurbTileSubtitle => 'تطبيقنا الآخر للذكر والتسبيح';

  @override
  String get thankYouForUsing => 'شكراً لاستخدامك المئذنة الرقمية.';

  @override
  String get appAlwaysFree =>
      'سيظل هذا التطبيق مجانياً وخالياً من الإعلانات دائماً.';

  @override
  String get rateDigitalMinaret => 'قيّم المئذنة الرقمية';

  @override
  String get couldNotOpenLink => 'تعذّر فتح الرابط على هذا الجهاز.';

  @override
  String couldNotPlayPreview(String error) {
    return 'تعذّر تشغيل معاينة الأذان: $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return 'تعذّرت جدولة الإشعارات بالكامل: $error';
  }

  @override
  String couldNotContinue(String error) {
    return 'تعذّرت المتابعة. يرجى المحاولة مرة أخرى. ($error)';
  }

  @override
  String get hadithOfTheDay => 'حديث اليوم';

  @override
  String get ramadanDua => 'دعاء رمضان';

  @override
  String get verseFromQuran => 'آية من القرآن الكريم';

  @override
  String get hadithBody =>
      'أتاكم شهر رمضان، شهرٌ مبارك فرض الله عليكم صيامه. (النسائي)';

  @override
  String get duaBody =>
      'اللهم إني أسألك حبّك، وحبّ من يحبّك، والعمل الذي يبلّغني حبّك.';

  @override
  String get verseBody =>
      'يَا أَيُّهَا الَّذِينَ آمَنُوا كُتِبَ عَلَيْكُمُ الصِّيَامُ كَمَا كُتِبَ عَلَى الَّذِينَ مِن قَبْلِكُمْ لَعَلَّكُمْ تَتَّقُونَ. (البقرة ٢:١٨٣)';

  @override
  String get purchaseDidNotComplete => 'لم تكتمل عملية الشراء.';

  @override
  String get thankYou => 'شكراً لك';

  @override
  String get feedbackSubject => 'ملاحظات حول المئذنة الرقمية';

  @override
  String get mailCouldNotBeOpened => 'تعذّر فتح تطبيق البريد.';

  @override
  String get openMailApp => 'فتح تطبيق البريد';

  @override
  String get subject => 'الموضوع';

  @override
  String get yourFeedback => 'ملاحظاتك';

  @override
  String get feedbackHint =>
      'سيفتح هذا تطبيق البريد الافتراضي مع حقول معبّأة مسبقاً.';

  @override
  String get privacyNoAccountRequired => 'لا يلزم إنشاء حساب';

  @override
  String get privacyNoAccountBody =>
      'يمكنك استخدام التطبيق دون إنشاء حساب أو مشاركة بيانات شخصية.';

  @override
  String get privacyLocationOnDevice => 'الموقع يبقى على الجهاز';

  @override
  String get privacyLocationBody =>
      'يُستخدم الموقع فقط لحساب مواقيت الصلاة ويُخزَّن محلياً على هاتفك.';

  @override
  String get privacyNoAds => 'لا إعلانات ولا تتبّع';

  @override
  String get privacyNoAdsBody =>
      'لا يحتوي التطبيق على أي حزمة إعلانية أو تتبّع تحليلي افتراضياً.';

  @override
  String get privacyNotificationsLocal => 'الإشعارات محلية';

  @override
  String get privacyNotificationsBody =>
      'تُجدوَل إشعارات الصلاة وتُطلَق مباشرة على الجهاز.';

  @override
  String get privacyFeedbackOptIn => 'الملاحظات اختيارية';

  @override
  String get privacyFeedbackBody =>
      'عند الضغط على الملاحظات، يُفتح تطبيق البريد الافتراضي. لا يُرسَل شيء تلقائياً.';

  @override
  String get widgetSetupTitle => 'إعداد الودجت';

  @override
  String get widgetLiveTitle => 'ودجت مباشر';

  @override
  String get widgetLiveBody =>
      'يعرض الودجت الصلاة الحالية والصلاة التالية والوقت المتبقي. تُحدَّث البيانات عند حساب/مزامنة مواقيت الصلاة، ويُحدَّث الجدول الزمني كل دقيقة.';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'اضغط مطوّلاً على الشاشة الرئيسية > + > المئذنة الرقمية > اختر الحجم > إضافة الودجت.\nإذا لم يظهر بعد التحديث: أزل الودجت، افتح التطبيق مرة، ثم أضفه مجدداً.';

  @override
  String get widgetAndroidTitle => 'Android';

  @override
  String get widgetAndroidBody =>
      'اضغط مطوّلاً على الشاشة الرئيسية > الودجات > المئذنة الرقمية.\nإذا كانت البيانات قديمة: أزل الودجت وأعد إضافته، وافتح التطبيق مرة لإرسال مواقيت جديدة.';

  @override
  String get widgetTypographyTitle => 'الخطوط';

  @override
  String get widgetTypographyBody =>
      'خطوط الودجت متوافقة مع نمط التطبيق (Cinzel + Manrope) على كل من iOS وAndroid.';

  @override
  String get language => 'اللغة';

  @override
  String get hijriMuharram => 'محرّم';

  @override
  String get hijriSafar => 'صفر';

  @override
  String get hijriRabiAwwal => 'ربيع الأول';

  @override
  String get hijriRabiThani => 'ربيع الثاني';

  @override
  String get hijriJumadaAwwal => 'جمادى الأولى';

  @override
  String get hijriJumadaThani => 'جمادى الآخرة';

  @override
  String get hijriRajab => 'رجب';

  @override
  String get hijriShaaban => 'شعبان';

  @override
  String get hijriRamadan => 'رمضان';

  @override
  String get hijriShawwal => 'شوّال';

  @override
  String get hijriDhuAlQadah => 'ذو القعدة';

  @override
  String get hijriDhuAlHijjah => 'ذو الحجة';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return '$day $month $year هـ';
  }

  @override
  String get eidAlFitr => 'صلاة عيد الفطر';

  @override
  String get eidAlAdha => 'صلاة عيد الأضحى';

  @override
  String get qibla => 'القبلة';

  @override
  String get towardsTheQibla => 'اتجاه القبلة';

  @override
  String get compassNotAvailable => 'مستشعر البوصلة غير متوفر على هذا الجهاز.';

  @override
  String get locationRequiredForQibla => 'الموقع مطلوب لتحديد اتجاه القبلة.';

  @override
  String get paTitle => 'منبه الصلاة';

  @override
  String get paHowItWorks => 'كيف يعمل المنبه؟';

  @override
  String get paTahajjudAlarm => 'منبه التهجد';

  @override
  String get paSabahAlarm => 'منبه الفجر';

  @override
  String get paPresetLastThird => 'الثلث الأخير من الليل';

  @override
  String get paPresetLastThirdSubtitle => 'وقت الاستيقاظ المستحب';

  @override
  String get paPresetLastSixth => 'السدس الأخير من الليل';

  @override
  String get paPresetLastSixthSubtitle => 'تهجد قصير / أقرب وقت للاستيقاظ';

  @override
  String get paBadgeMostVirtuous => 'أفضل الأوقات';

  @override
  String get paCustomTime => 'وقت مخصص';

  @override
  String paRangeBetween(String start, String end) {
    return 'بين $start و$end';
  }

  @override
  String get paSelect => 'اختيار';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return 'الشروق $shuruq · آخر وقت $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return '$minutes دقيقة قبل الشروق';
  }

  @override
  String paMinutesBeforeFajr(int minutes) {
    return '$minutes دقيقة قبل الفجر';
  }

  @override
  String paTahajjudFajrInfo(String fajr) {
    return 'الفجر $fajr';
  }

  @override
  String get paSaved => 'تم حفظ إعدادات المنبه.';

  @override
  String get paSave => 'حفظ';

  @override
  String paClampedNotice(String time) {
    return 'تم تعديل وقتك ليناسب النطاق المسموح: $time';
  }

  @override
  String get paTooShortTahajjud =>
      'هذه الليلة أقصر من أن تسمح بتحديد وقت تهجد مخصص.';

  @override
  String get paTooShortSabah =>
      'المدة بين الفجر والشروق أقصر من أن تسمح بوقت مخصص.';

  @override
  String get paNeedLocation => 'حدّد موقعك أولًا، ثم يمكنك ضبط المنبه.';

  @override
  String get paGuideTitle => 'دليل المنبه';

  @override
  String get paGuideIntro =>
      'يمتد الليل من أذان المغرب إلى أذان الفجر ويُقسَّم إلى أجزاء. يوقظك المنبه في الجزء المناسب.';

  @override
  String get paNightJourney => 'رحلة الليل';

  @override
  String get paMarkerEvening => 'المغرب';

  @override
  String get paMarkerFajr => 'الفجر';

  @override
  String get paGuideAlarmTeaser =>
      'الغفوة، مهمة المشي، التنبيه العاجل وتسليم الفجر';

  @override
  String get paAlarmBlock1Heading => 'أوقِف المنبه بالمشي';

  @override
  String get paAlarmBlock1Body =>
      'لإيقاف المنبه عليك أن تنهض فعلًا وتخطو بضع خطوات. لا تكفي هزة واحدة أو فتح قفل الشاشة. تؤكد هذه الميزة قيامك من النوم فقط، ولا تكشف أداء الصلاة.';

  @override
  String get paAlarmBlock2Heading => 'غفوة ذكية';

  @override
  String get paAlarmBlock2Body =>
      'كلما ضاق الوقت قصرت فترة الغفوة؛ وبعد ثلاث غفوات يرنّ المنبه كل دقيقة واحدة. وفي آخر 10 دقائق تُعطَّل الغفوة تمامًا.';

  @override
  String get paAlarmBlock3Heading => 'تنبيه عاجل';

  @override
  String get paAlarmBlock3Body =>
      'عند حلول الدقائق الأخيرة وأنت ما زلت في الفراش، يرتفع المنبه إلى أعلى مستوى وينبهك بطريقة لا يمكن تجاهلها.';

  @override
  String get paAlarmBlock4Heading => 'تسليم الفجر';

  @override
  String get paAlarmBlock4Body =>
      'عند دخول الفجر تنتهي مرحلة التهجد ويُسلَّم التحكم إلى منبه الفجر.';

  @override
  String get paRingTahajjudHeadline => 'وقت التهجد';

  @override
  String get paRingSabahHeadline => 'صلاة الفجر';

  @override
  String paRingTimeToFajr(String time) {
    return 'الوقت حتى الفجر: $time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return 'الوقت حتى الشروق: $time';
  }

  @override
  String get paRingEmergency => 'عاجل: الوقت ينفد وأنت ما زلت في الفراش!';

  @override
  String get paRingWalkToStop => 'امشِ لإيقاف المنبه';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total خطوة';
  }

  @override
  String get paRingNotShake => 'لا تكفي هزة واحدة أو فتح قفل الشاشة.';

  @override
  String get paRingSnooze => 'غفوة';

  @override
  String get paRingSnoozeShort => 'غفوة (دقيقة)';

  @override
  String get paRingSnoozeOff => 'إيقاف الغفوة';

  @override
  String get paRingSnoozeDenied =>
      'الوقت ضيق — الغفوة موقَفة. انهض وامشِ من فضلك.';

  @override
  String get paNotifChannelDesc => 'منبهات التهجد وصلاة الفجر';

  @override
  String get paNotifTahajjudBody =>
      'انهض — ما زال هناك وقت لقيام الليل. امشِ لإيقاف المنبه.';

  @override
  String get paNotifSabahBody =>
      'اقترب الشروق. انهض لصلاة الفجر؛ امشِ لإيقاف المنبه.';

  @override
  String get paMissedTahajjud => 'فاتك التهجد — لقد استيقظت لصلاة الفجر.';

  @override
  String get paSettingsSubtitle => 'منبه يخرجك من الفراش للتهجد والفجر';

  @override
  String get paSettingsHowItWorksSubtitle =>
      'تقسيم الليل، مهمة المشي وتسليم الفجر';

  @override
  String get paRepeat => 'تكرار';

  @override
  String get paEveryDay => 'كل يوم';

  @override
  String get paRequireWalk => 'إيقاف بالمشي';

  @override
  String get paRequireWalkSubtitle => 'انهض من السرير بالمشي بضع خطوات';

  @override
  String get paRingDismiss => 'إيقاف';

  @override
  String get paDemoTitle => 'اختبر المنبه';

  @override
  String get paDemoSubtitle =>
      'عيّن منبهًا لمرة واحدة للتأكد من أنه يعمل على هذا الجهاز';

  @override
  String get paDemoIn10s => 'بعد 10 ثوان';

  @override
  String get paDemoIn1m => 'بعد دقيقة';

  @override
  String get paDemoScheduled =>
      'تم ضبط منبه الاختبار. اقفل الشاشة — سيرنّ بعد قليل.';

  @override
  String get paAlarmSound => 'صوت المنبه';

  @override
  String get paSoundClassic => 'كلاسيكي';

  @override
  String get paSoundChime => 'جرس';

  @override
  String get paSoundPulse => 'نبض';

  @override
  String get paSoundMarimba => 'ماريمبا';

  @override
  String get paSoundDigital => 'رقمي';

  @override
  String get paSoundKalimba => 'كاليمبا';

  @override
  String get paSoundHarp => 'قيثارة';

  @override
  String get paSoundBirdsong => 'تغريد الطيور';

  @override
  String get paSoundGentle => 'استيقاظ هادئ';

  @override
  String get paSoundRipple => 'تموّج';

  @override
  String get paSoundLoud => 'قوي';

  @override
  String get paGaitUnavailable => 'تعذّر اكتشاف الخطوات — أوقف يدويًا';

  @override
  String get premium => 'بريميوم';

  @override
  String get premiumSubtitle =>
      'ادعم التطبيق — تبقى جميع الميزات مجانية للجميع.';

  @override
  String get premiumExplanation =>
      'تطبيق Digital Minaret مجاني تمامًا: بلا إعلانات وبلا ميزات مقفلة — وسيبقى كذلك. لا يفتح بريميوم أي ميزة؛ بل يساهم اشتراكك في تكاليف الخوادم والصيانة والتطوير، وتحصل على شارة الداعم شكرًا لك.';

  @override
  String premiumPerYear(String price) {
    return '$price / سنويًا';
  }

  @override
  String get premiumJoin => 'الاشتراك في بريميوم';

  @override
  String get premiumActiveTitle => 'أنت داعم';

  @override
  String get premiumActiveMessage =>
      'شكرًا لدعمك Digital Minaret. مساهمتك تغطي تكاليف الخوادم والتطوير وتُبقي التطبيق مجانيًا للجميع.';

  @override
  String get supporterBadge => 'داعم';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get restoreDone => 'تمت استعادة مشترياتك.';

  @override
  String get restoreNone => 'لم يتم العثور على عملية شراء سابقة.';

  @override
  String get manageSubscription => 'إدارة الاشتراك';

  @override
  String get premiumUnavailable =>
      'بريميوم غير متاح حاليًا. حاول مرة أخرى لاحقًا.';

  @override
  String get premiumLegal =>
      'يتجدد سنويًا. يمكنك الإلغاء في أي وقت من إعدادات حساب المتجر.';

  @override
  String get termsOfUse => 'شروط الاستخدام (EULA)';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get rateCardBody =>
      'تطبيق Digital Minaret مجاني وبلا إعلانات. كلمات قليلة منك في المتجر تساعد غيرك على العثور عليه.';

  @override
  String get rateCardButton => 'كتابة تقييم';

  @override
  String get premiumPromptBody =>
      'تطبيق Digital Minaret مجاني بالكامل وسيبقى كذلك دائمًا — بريميوم لا يفتح أي ميزة جديدة. إذا رغبت في المساهمة في تغطية تكاليف الخوادم والصيانة وتطوير تطبيقات مفيدة كهذا، فإن أن تصبح داعمًا لبريميوم هو وسيلة صغيرة واختيارية للمساعدة. لا ضغط إطلاقًا — نشكرك لاستخدام التطبيق على أي حال.';

  @override
  String get premiumPromptCta => 'اطّلع على بريميوم';

  @override
  String get paPrayerTimesAlarm => 'منبهات أوقات الصلاة';

  @override
  String get paPrayerTimesAlarmSubtitle =>
      'اختياري: منبه عادي عند الصلوات التي تختارها، دون الحاجة إلى المشي.';

  @override
  String get paPrayerAlarmLead => 'وقت الرنين';

  @override
  String get paPrayerAlarmOnTime => 'في الوقت';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return 'قبل $minutes د';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return 'حان وقت $prayer';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayer بعد $minutes د';
  }

  @override
  String get paAlarmKitDenied =>
      'تم الحفظ. ليرنّ في الوضع الصامت، اسمح بالمنبهات لـ Digital Minaret من الإعدادات.';

  @override
  String get paEdit => 'تعديل';

  @override
  String get paAutoSave => 'تُحفظ التغييرات تلقائيًا';

  @override
  String get paNoPrayersPicked => 'لم تُختر أي صلاة';

  @override
  String get paRingDhikrToStop => 'اذكر لإيقاف المنبه';

  @override
  String get paDhikrTapHint => 'المس الشاشة مع كل ذكر';

  @override
  String paDhikrPace(int count) {
    return 'بلا عجلة · $count مرات كحد أقصى كل 10 ثوانٍ';
  }

  @override
  String get paDhikrTooFast =>
      'سريع جدًا، أُعيد العدّ من الصفر. اذكر مع كل لمسة.';

  @override
  String get paDhikrDoneTitle => 'تقبّل الله';

  @override
  String get paDhikrDoneBody => 'توقف المنبه. صلاة مباركة.';

  @override
  String get paDhikrQurbTitle => 'هذا العدّاد من تطبيق Qurb';

  @override
  String get paDhikrQurbBody => 'جرّب Qurb لأذكارك وأهدافك اليومية.';

  @override
  String get paDhikrQurbButton => 'تنزيل';

  @override
  String get paDhikrClose => 'إغلاق';

  @override
  String get paMissionTitle => 'كيف يتوقف المنبه؟';

  @override
  String get paMissionNone => 'عادي';

  @override
  String get paMissionNoneSub => 'المس للإيقاف، مع الغفوة';

  @override
  String get paMissionWalk => 'المشي';

  @override
  String get paMissionDhikr => 'الذكر';

  @override
  String get paMissionDhikrSub => 'عدّ ذكرًا عشوائيًا في كل مرة (33–129)';

  @override
  String get paMissionSink => 'المغسلة';

  @override
  String get paMissionSinkSub => 'صورة مغسلتك والماء يجري';

  @override
  String get paMissionSoon => 'قريبًا';

  @override
  String get paDhikrMeaning1 => '';

  @override
  String get paDhikrMeaning2 => '(الأنبياء: 87)';

  @override
  String get paDhikrMeaning3 => '';

  @override
  String get paDhikrMeaning4 => '';

  @override
  String get paDhikrMeaning5 => '';

  @override
  String get paDhikrMeaning6 => '';

  @override
  String get paDhikrMeaning7 => '';

  @override
  String get paDhikrMeaning8 => '';

  @override
  String get paDhikrMeaning9 => '';

  @override
  String get paDhikrMeaning10 => '';

  @override
  String get paSuggestCardTitle => 'هل لديك طريقة للاستيقاظ للصلاة؟';

  @override
  String get paSuggestCardBody =>
      'اقترحها؛ قد تصبح أفضل الأفكار طرقًا جديدة لإيقاف المنبّه.';

  @override
  String get paSuggestTitle => 'اقترح طريقة';

  @override
  String get paSuggestIntro =>
      'ما الذي يساعدك على القيام للصلاة؟ شاركنا به. الأفكار التي تنفع كثيرين قد تصبح طرقًا جديدة لإيقاف المنبّه.';

  @override
  String get paSuggestKindLabel => 'ما نوع الطريقة؟';

  @override
  String get paSuggestKindTask => 'مهمة';

  @override
  String get paSuggestKindSound => 'صوت';

  @override
  String get paSuggestKindHabit => 'عادة';

  @override
  String get paSuggestKindOther => 'أخرى';

  @override
  String get paSuggestMethodLabel => 'طريقتك في سطر واحد';

  @override
  String get paSuggestMethodHint => 'مثال: الوضوء قبل إيقاف المنبّه';

  @override
  String get paSuggestDetailsLabel => 'كيف تعمل؟ (اختياري)';

  @override
  String get paSuggestNameLabel => 'اسمك (اختياري)';

  @override
  String get paSuggestSend => 'افتح البريد للإرسال';

  @override
  String get paSuggestNote =>
      'سيُفتح تطبيق البريد وكل شيء معبّأ؛ فقط اضغط إرسال.';

  @override
  String get paRingSinkToStop => 'اذهب إلى المغسلة لإيقافه';

  @override
  String get paSinkSetupTitle => 'مغسلتك';

  @override
  String get paSinkSetupIntro =>
      'التقط 3 صور للمغسلة التي تتوضأ عندها. عندما يرن المنبّه ستصوّرها مرة أخرى وتفتح الماء.';

  @override
  String get paSinkShot1 => 'الضوء مضاء، من الأمام';

  @override
  String get paSinkShot2 => 'خطوة إلى الجانب';

  @override
  String get paSinkShot3 => 'ضوء خافت، كما في الليل';

  @override
  String get paSinkTapToShoot => 'اضغط للتصوير';

  @override
  String get paSinkPrivacy =>
      'اجعل الصنبور والحوض في الصورة. الصور لا تغادر هاتفك.';

  @override
  String get paSinkSave => 'حفظ';

  @override
  String get paSinkChange => 'صور المغسلة · تغيير';

  @override
  String get paSinkTryTitle => 'جرّب قبل المنبّه';

  @override
  String get paSinkTryPhoto => 'جرّب صورة';

  @override
  String get paSinkTryWater => 'جرّب صوت الماء';

  @override
  String get paSinkTryMatch => 'هذه مغسلتك';

  @override
  String get paSinkTryNoMatch => 'لا تبدو هذه مغسلتك';

  @override
  String paSinkScore(String score, String limit) {
    return 'الفرق $score · الحد $limit';
  }

  @override
  String paSinkWaterLevel(int percent) {
    return 'صوت الماء: $percent%';
  }

  @override
  String get paSinkCameraDenied =>
      'الوصول إلى الكاميرا مغلق. فعّله من الإعدادات › Digital Minaret.';

  @override
  String get paSinkMicDenied =>
      'الوصول إلى الميكروفون مغلق، فلا يمكن سماع الماء. فعّله من الإعدادات › Digital Minaret.';

  @override
  String get paSinkNotSetUp =>
      'صور المغسلة غير موجودة، لذا يتوقف هذا المنبّه بلمسة.';

  @override
  String paSinkStep(int n) {
    return 'الخطوة $n من 2';
  }

  @override
  String get paSinkGoTitle => 'اذهب إلى المغسلة وافتح الماء';

  @override
  String get paSinkGoBody => 'ثم صوّر المغسلة من زاوية صورك المحفوظة.';

  @override
  String get paSinkOpenCamera => 'افتح الكاميرا';

  @override
  String get paSinkChecking => 'جارٍ التحقق…';

  @override
  String get paSinkNoMatch =>
      'لا تبدو هذه مغسلتك. حاول مجددًا من زاوية صورك المحفوظة.';

  @override
  String get paSinkSkipPhoto => 'الصورة لا تنجح؟ انتقل إلى خطوة الماء';

  @override
  String get paSinkRecognized => 'تم التعرف على المغسلة';

  @override
  String get paSinkListening => 'جارٍ الاستماع إلى الماء الجاري…';

  @override
  String get paSinkListeningBody =>
      'قرّب الهاتف من الصنبور. يصمت المنبّه أثناء الاستماع.';

  @override
  String get paSinkNoWater => 'لم أسمع الماء. افتح الصنبور أكثر قليلًا.';

  @override
  String get paSinkListenAgain => 'استمع مجددًا';

  @override
  String get paSinkDoneTitle => 'الماء يجري';

  @override
  String get paSinkDoneBody => 'توقف المنبّه. توضأ؛ الصلاة تنتظرك.';

  @override
  String get homeLayout => 'الشاشة الرئيسية';

  @override
  String get homeLayoutPickerTitle => 'اختر شاشتك الرئيسية';

  @override
  String get homeLayoutNextFocus => 'الصلاة القادمة أولاً';

  @override
  String get homeLayoutNextFocusDesc =>
      'الصلاة القادمة كبيرة، والحالية صغيرة فوقها.';

  @override
  String get homeLayoutCurrentFocus => 'الصلاة الحالية أولاً';

  @override
  String get homeLayoutCurrentFocusDesc =>
      'الصلاة الحالية كبيرة، والقادمة صغيرة تحتها.';

  @override
  String get homeLayoutClassic => 'كلاسيكي';

  @override
  String get homeLayoutClassicDesc =>
      'التصميم الأصلي: الصلاة الحالية كبيرة والقادمة في سطر واحد.';

  @override
  String get homeLayoutAllTimes => 'كل الأوقات معاً';

  @override
  String get homeLayoutAllTimesDesc =>
      'جميع أوقات الصلاة في شاشة واحدة دون تمرير.';

  @override
  String get homeLayoutSelected => 'محدد';

  @override
  String get homeLayoutUse => 'استخدم هذا التصميم';

  @override
  String get homeLayoutSwipeHint => 'اسحب لمزيد من التصاميم';

  @override
  String get homeLayoutDay => 'نهار';

  @override
  String get homeLayoutNight => 'ليل';

  @override
  String get settingOn => 'مفعّل';

  @override
  String get settingOff => 'متوقف';

  @override
  String get holyDayThreeMonths => 'بداية الأشهر الثلاثة';

  @override
  String get holyDayRegaib => 'ليلة الرغائب';

  @override
  String get holyDayMirac => 'ليلة المعراج';

  @override
  String get holyDayBerat => 'ليلة البراءة';

  @override
  String get holyDayRamadanStart => 'أول أيام رمضان';

  @override
  String get holyDayKadir => 'ليلة القدر';

  @override
  String get holyDayEidFitr => 'عيد الفطر';

  @override
  String get holyDayEidAdha => 'عيد الأضحى';

  @override
  String get holyDayHijriNewYear => 'رأس السنة الهجرية';

  @override
  String get holyDayAshura => 'يوم عاشوراء';

  @override
  String get holyDayMevlid => 'المولد النبوي';

  @override
  String holyDayNightOf(String date) {
    return '$date بعد المغرب';
  }

  @override
  String get holyDayGreetKandil => 'ليلة مباركة عليك';

  @override
  String get holyDayGreetKadir => 'ليلة قدر مباركة عليك';

  @override
  String get holyDayGreetRamadan => 'رمضان مبارك';

  @override
  String get holyDayGreetEid => 'عيد مبارك';

  @override
  String get holyDayGreetNewYear => 'سنة هجرية مباركة';

  @override
  String get holyDayGreetAshura => 'يوم عاشوراء مبارك';

  @override
  String get holyDayGreetThreeMonths => 'أشهر مباركة عليك';

  @override
  String get holyDayBodyNight =>
      'خصّص لنفسك بضع دقائق الليلة: ركعات قليلة، ودعاء صادق، وشيء من التفكر.';

  @override
  String get holyDayBodyDay =>
      'خصّص لقلبك بضع دقائق اليوم: ركعات قليلة، ودعاء صادق، وشيء من التفكر.';

  @override
  String get holyDayThreeMonthsBegan =>
      'بدأت اليوم الأشهر الثلاثة: رجب وشعبان ورمضان.';

  @override
  String get holyDayContinue => 'متابعة';

  @override
  String get holyDaySetNightAlarm => 'اضبط منبّهًا لهذه الليلة';

  @override
  String holyDayNotifTonight(String name) {
    return 'الليلة: $name';
  }

  @override
  String get imsakiyeTitle => 'إمساكية';

  @override
  String imsakiyeRamadanYear(int year) {
    return 'رمضان $year';
  }

  @override
  String imsakiyeDayOf(int day) {
    return 'اليوم $day من رمضان';
  }

  @override
  String get imsakiyeUntilImsak => 'المتبقي على الإمساك';

  @override
  String get imsakiyeUntilIftar => 'المتبقي على الإفطار';

  @override
  String imsakiyeUntilRamadan(int days) {
    return '$days يومًا على رمضان';
  }

  @override
  String imsakiyeStarts(String date) {
    return 'يبدأ $date';
  }

  @override
  String get imsakiyeImsak => 'الإمساك';

  @override
  String get imsakiyeIftar => 'الإفطار';

  @override
  String get imsakiyeColDay => 'اليوم';

  @override
  String get imsakiyeAccepted => 'تقبّل الله صيامكم';

  @override
  String get sahurAlarmTitle => 'منبّه السحور';

  @override
  String get sahurAlarmSubtitle => 'يرنّ كل ليلة في رمضان قبل الإمساك.';

  @override
  String sahurAlarmNext(String when) {
    return 'التالي: $when';
  }

  @override
  String get sahurLeadTitle => 'كم قبل الإمساك؟';

  @override
  String sahurLeadMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String get sahurRingHeadline => 'وقت السحور';

  @override
  String sahurRingTimeToImsak(String time) {
    return 'المتبقي على الإمساك: $time';
  }

  @override
  String get sahurNotifBody => 'حان وقت الاستيقاظ للسحور.';

  @override
  String kadirInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days أيام على ليلة القدر',
      one: 'ليلة القدر غدًا',
    );
    return '$_temp0';
  }

  @override
  String holyDayNotifTomorrow(String name) {
    return 'غدًا: $name';
  }

  @override
  String holyDayNotifInDays(String name, int days) {
    return 'بعد $days أيام: $name';
  }
}
