// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Digital Minaret';

  @override
  String get prayerFajr => 'Sabah';

  @override
  String get prayerSunrise => 'Güneş';

  @override
  String get prayerDhuhr => 'Öğle';

  @override
  String get prayerAsr => 'İkindi';

  @override
  String get prayerMaghrib => 'Akşam';

  @override
  String get prayerIsha => 'Yatsı';

  @override
  String get prayerJumuah => 'Cuma';

  @override
  String get prayerIftar => 'İftar';

  @override
  String get prayerSuhoor => 'Sahur';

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
  String get suhoorEnds => 'SAHUR BİTİŞİ';

  @override
  String get iftarTime => 'İFTAR VAKTİ';

  @override
  String get upNext => 'Sıradaki vakit';

  @override
  String get tomorrow => 'yarın';

  @override
  String get nowLabel => 'Şu an';

  @override
  String timeRemaining(String time) {
    return '$time kaldı';
  }

  @override
  String get unknown => 'Bilinmiyor';

  @override
  String get welcome => 'Hoş Geldiniz';

  @override
  String get welcomeSubtitle =>
      'Doğru namaz vakitleri için konum, hesaplama yöntemi ve mezhep ayarlarını yapın.';

  @override
  String get continueButton => 'Devam';

  @override
  String get getStarted => 'Başla';

  @override
  String get close => 'Kapat';

  @override
  String get ok => 'Tamam';

  @override
  String get notNow => 'Şimdi Değil';

  @override
  String get submit => 'Gönder';

  @override
  String get cancel => 'İptal';

  @override
  String get download => 'İndir';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get settings => 'Ayarlar';

  @override
  String get stepLocation => '1. Konum';

  @override
  String get useCurrentLocation => 'Mevcut Konumu Kullan';

  @override
  String get locationPurpose =>
      'Konumunuz namaz vakitlerini ve kıble yönünü hesaplamak için kullanılır. Dilerseniz şehri kendiniz de girebilirsiniz.';

  @override
  String get enterLocation => 'Konum Girin';

  @override
  String get searchLocation => 'Konum Ara';

  @override
  String get cityOrAddress => 'Şehir veya adres';

  @override
  String get noLocationSelected => 'Konum seçilmedi';

  @override
  String locationSetTo(String cityName) {
    return 'Konum $cityName olarak ayarlandı. Namaz vakitleri güncellendi.';
  }

  @override
  String get locationUpdated =>
      'Konum güncellendi ve namaz vakitleri yenilendi.';

  @override
  String get unableToGetLocation => 'Konum alınamadı. Manuel aramayı deneyin.';

  @override
  String get stepCalculationMethod => '2. Hesaplama Yöntemi';

  @override
  String get stepAsrMadhab => '3. İkindi Mezhebi';

  @override
  String get stepFullAdhanPack => '4. Tam Ezan Paketi';

  @override
  String get adhanPackNote =>
      'Bildirim ezanı 30 saniye olarak sabitlenmiştir. Bu seçim, bildirime dokunduğunuzda çalınacak tam ezan içindir.';

  @override
  String get methodIsna => 'Kuzey Amerika (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'İslam Dünyası Birliği';

  @override
  String get methodTurkeyDiyanet => 'Türkiye Diyanet';

  @override
  String get methodEgyptian => 'Mısır';

  @override
  String get methodKarachi => 'Karachi (UISC)';

  @override
  String get methodUmmAlQura => 'Ümmü\'l-Kura (Mekke)';

  @override
  String get methodDubai => 'Dubai (Körfez Bölgesi)';

  @override
  String get methodSingapore => 'Singapur / Güneydoğu Asya';

  @override
  String get methodTehran => 'Tahran (İran)';

  @override
  String get methodFranceUoif => 'Fransa (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'Hanefi Dışı';

  @override
  String get madhabHanafi => 'Hanefi';

  @override
  String get asrMadhab => 'İkindi Mezhebi';

  @override
  String get madhabNonHanafiHint => 'Şafi, Maliki, Hanbeli';

  @override
  String get asrMadhabNote =>
      'Hanefi\'de ikindi daha geç başlar (cismin gölgesi boyunun iki katı olunca); diğer mezheplerde daha erken (gölge = boy). Diyanet ve dünyanın çoğu Hanefi Dışı\'nı kullanır.';

  @override
  String get madhabHanafiConfirmTitle => 'Hanefi İkindi';

  @override
  String get madhabHanafiConfirmBody =>
      'Hanefi mezhebinde İkindi vakti, diğer mezheplere göre yaklaşık bir saat daha geç başlar. Diyanet dahil çoğu resmî takvim standart (Hanefi dışı) ikindiyi kullanır; bu yüzden Hanefi seçersen İkindi\'yi takvimlerden daha geç görürsün. Yine de Hanefi ikindiyi kullanmak istiyor musun?';

  @override
  String get madhabHanafiConfirmAccept => 'Hanefi\'yi kullan';

  @override
  String get highLatitudeRule => 'Yüksek Enlem Kuralı';

  @override
  String get highLatitudeRuleNote =>
      'Yalnızca kuzey enlemlerde (örn. Kuzey Avrupa) yaz aylarında, gerçek şafak oluşmadığında Sabah ve Yatsı\'yı etkiler. Yerel camin farklı değilse Otomatik\'te bırak.';

  @override
  String get hlrAuto => 'Otomatik (önerilen)';

  @override
  String get hlrAutoHint => 'Metoduna en uygun kural';

  @override
  String get hlrAngle => 'Açı tabanlı';

  @override
  String get hlrAngleHint => 'Kısa geceye orantılı';

  @override
  String get hlrSeventh => 'Gecenin 1/7\'si';

  @override
  String get hlrSeventhHint => 'Sabit 1/7 gece';

  @override
  String get hlrMidnight => 'Gece yarısı';

  @override
  String get hlrMidnightHint => 'Akşam ile sabah ortası';

  @override
  String get hlrNearestDay => 'Diyanet';

  @override
  String get hlrNearestDayHint => 'Diyanet yüksek-enlem tahmini';

  @override
  String get timeFormat => 'Saat Biçimi';

  @override
  String get tfSystem => 'Otomatik (cihaz)';

  @override
  String get tfH12 => '12 saat (ÖÖ/ÖS)';

  @override
  String get tfH24 => '24 saat';

  @override
  String get advancedSettings => 'Gelişmiş';

  @override
  String get fineTuneTitle => 'Vakit ince ayarı (dk)';

  @override
  String get fineTuneNote =>
      'Mahalle camine ya da takvime uydurmak için her vakti birkaç dakika kaydır.';

  @override
  String get scrollForAllTimes => 'Tüm vakitler aşağıda';

  @override
  String get location => 'Konum';

  @override
  String get calculation => 'Hesaplama';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get adhanAudio => 'Ezan Sesi';

  @override
  String get supportAndTrust => 'Destek ve Güven';

  @override
  String get permissionNeeded => 'İzin Gerekli';

  @override
  String get pleaseAllowNotifications =>
      'Lütfen iPhone Ayarlarından bildirimlere izin verin.';

  @override
  String get fullAdhanOnNotificationTap => 'Bildirime dokunulduğunda tam ezan';

  @override
  String get playDuaAfterAdhan => 'Ezandan sonra dua çal';

  @override
  String get lockScreenTimeline => 'Kilit ekranı vakit çizelgesi';

  @override
  String get whatsNewTitle => 'Yenilik';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'Kilit ekranı vakit çizelgesi: artık kilit ekranı ve Dynamic Island\'da günün vakitlerini bir bakışta görebilirsin. İstediğin zaman Ayarlar → Kilit ekranı vakit çizelgesi\'nden kapatabilirsin.';

  @override
  String get whatsNewLockStepTitle => 'Kilit ekranında';

  @override
  String get whatsNewLockStepBody =>
      'Günün vakitleri bir bakışta — aktif vakit, çizelge ve sonraki vakte canlı geri sayım. Telefonun kilitliyken bile güncellenir.';

  @override
  String get whatsNewSettingsStepTitle => 'İstediğin zaman kapat';

  @override
  String get whatsNewSettingsStepBody =>
      'Live Activity\'yi kilit ekranında istemiyorsan Ayarlar\'ı aç ve ‘Kilit ekranı vakit çizelgesi\'ni kapat.';

  @override
  String get whatsNewNext => 'İleri';

  @override
  String get whatsNewGotIt => 'Tamam';

  @override
  String adhanPackLabel(String packName) {
    return 'Ezan Paketi: $packName';
  }

  @override
  String get adhanPacks => 'Ezan Paketleri';

  @override
  String get downloadAdhanPack => 'Ezan Paketi İndir';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return '$packName cihazınıza indirilecek. Devam edilsin mi?';
  }

  @override
  String get downloadingAdhanPack => 'Ezan paketi indiriliyor...';

  @override
  String downloadFailed(String error) {
    return 'İndirme başarısız: $error';
  }

  @override
  String packDownloaded(String packName) {
    return '$packName indirildi.';
  }

  @override
  String get sendFeedback => 'Geri Bildirim Gönder';

  @override
  String get sendFeedbackSubtitle => 'Hızlı bir form açın';

  @override
  String get widgetSetup => 'Widget Kurulumu';

  @override
  String get widgetSetupSubtitle =>
      'Ana ekran widget\'ını nasıl ekleyip güncelleyeceğinizi öğrenin.';

  @override
  String get privacyNotes => 'Gizlilik Notları';

  @override
  String get privacyNotesSubtitle =>
      'Verilerin cihazda nasıl işlendiğini okuyun.';

  @override
  String get qurbTileTitle => 'Qurb: Zikir ve Tesbih';

  @override
  String get qurbTileSubtitle => 'Zikir çekmek için diğer uygulamamız';

  @override
  String get thankYouForUsing =>
      'Digital Minaret\'i kullandığınız için teşekkür ederiz.';

  @override
  String get appAlwaysFree =>
      'Bu uygulama her zaman reklamsız ve ücretsiz kalacaktır.';

  @override
  String get rateDigitalMinaret => 'Digital Minaret\'i Değerlendirin';

  @override
  String get couldNotOpenLink => 'Bu cihazda bağlantı açılamadı.';

  @override
  String couldNotPlayPreview(String error) {
    return 'Ezan önizlemesi oynatılamadı: $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return 'Bildirimler tam olarak planlanamadı: $error';
  }

  @override
  String couldNotContinue(String error) {
    return 'Devam edilemedi. Lütfen tekrar deneyin. ($error)';
  }

  @override
  String get hadithOfTheDay => 'Günün Hadisi';

  @override
  String get ramadanDua => 'Ramazan Duası';

  @override
  String get verseFromQuran => 'Kur\'an\'dan Ayet';

  @override
  String get hadithBody =>
      'Ramazan ayı geldi; Allah\'ın oruç tutmanızı farz kıldığı mübarek bir aydır. (Nesâî)';

  @override
  String get duaBody =>
      'Allah\'ım, Sen\'in sevgini, Seni sevenlerin sevgisini ve beni Senin sevgine yaklaştıracak amelleri nasip etmeni istiyorum.';

  @override
  String get verseBody =>
      'Ey iman edenler! Oruç, sizden öncekilere farz kılındığı gibi, sakınmanız için size de farz kılındı. (Bakara 2:183)';

  @override
  String get purchaseDidNotComplete => 'Satın alma tamamlanamadı.';

  @override
  String get thankYou => 'Teşekkürler';

  @override
  String get feedbackSubject => 'Digital Minaret Geri Bildirimi';

  @override
  String get mailCouldNotBeOpened => 'E-posta uygulaması açılamadı.';

  @override
  String get openMailApp => 'E-posta Uygulamasını Aç';

  @override
  String get subject => 'Konu';

  @override
  String get yourFeedback => 'Geri bildiriminiz';

  @override
  String get feedbackHint =>
      'Bu, varsayılan e-posta uygulamanızı önceden doldurulmuş alanlarla açar.';

  @override
  String get privacyNoAccountRequired => 'Hesap gerekmez';

  @override
  String get privacyNoAccountBody =>
      'Uygulamayı hesap oluşturmadan veya kişisel veri paylaşmadan kullanabilirsiniz.';

  @override
  String get privacyLocationOnDevice => 'Konum cihazda kalır';

  @override
  String get privacyLocationBody =>
      'Konum yalnızca namaz vakitlerini hesaplamak için kullanılır ve telefonunuzda yerel olarak saklanır.';

  @override
  String get privacyNoAds => 'Reklam yok, izleyici yok';

  @override
  String get privacyNoAdsBody =>
      'Uygulamada reklam SDK\'sı ve varsayılan olarak analitik takibi bulunmamaktadır.';

  @override
  String get privacyNotificationsLocal => 'Bildirimler yereldir';

  @override
  String get privacyNotificationsBody =>
      'Namaz bildirimleri doğrudan cihazda planlanır ve tetiklenir.';

  @override
  String get privacyFeedbackOptIn => 'Geri bildirim isteğe bağlıdır';

  @override
  String get privacyFeedbackBody =>
      'Geri bildirime dokunursanız varsayılan e-posta uygulamanız açılır. Otomatik olarak hiçbir şey gönderilmez.';

  @override
  String get widgetSetupTitle => 'Widget Kurulumu';

  @override
  String get widgetLiveTitle => 'Canlı Widget';

  @override
  String get widgetLiveBody =>
      'Widget mevcut namazı, sonraki namazı ve kalan süreyi gösterir. Veriler uygulama namaz vakitlerini hesapladığında güncellenir ve zaman çizelgesi her dakika yenilenir.';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'Ana Ekrana uzun basın > + > Digital Minaret > boyut seçin > Widget Ekle.\nGüncelleme sonrası görünmüyorsa: widget\'ı kaldırın, uygulamayı bir kez açın, sonra tekrar ekleyin.';

  @override
  String get widgetAndroidTitle => 'Android';

  @override
  String get widgetAndroidBody =>
      'Ana Ekrana uzun basın > Widget\'lar > Digital Minaret.\nEskiyse: widget\'ı kaldırıp tekrar ekleyin ve güncel vakitleri göndermek için uygulamayı bir kez açın.';

  @override
  String get widgetTypographyTitle => 'Tipografi';

  @override
  String get widgetTypographyBody =>
      'Widget tipografisi hem iOS hem de Android\'de uygulama stiliyle (Cinzel + Manrope) uyumludur.';

  @override
  String get language => 'Dil';

  @override
  String get hijriMuharram => 'Muharrem';

  @override
  String get hijriSafar => 'Safer';

  @override
  String get hijriRabiAwwal => 'Rebiülevvel';

  @override
  String get hijriRabiThani => 'Rebiülahir';

  @override
  String get hijriJumadaAwwal => 'Cemaziyelevvel';

  @override
  String get hijriJumadaThani => 'Cemaziyelahir';

  @override
  String get hijriRajab => 'Recep';

  @override
  String get hijriShaaban => 'Şaban';

  @override
  String get hijriRamadan => 'Ramazan';

  @override
  String get hijriShawwal => 'Şevval';

  @override
  String get hijriDhuAlQadah => 'Zilkade';

  @override
  String get hijriDhuAlHijjah => 'Zilhicce';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return '$day $month $year';
  }

  @override
  String get eidAlFitr => 'Ramazan Bayramı Namazı';

  @override
  String get eidAlAdha => 'Kurban Bayramı Namazı';

  @override
  String get qibla => 'Kıble';

  @override
  String get towardsTheQibla => 'KIBLE YONU';

  @override
  String get compassNotAvailable => 'Bu cihazda pusula sensoru bulunmuyor.';

  @override
  String get locationRequiredForQibla =>
      'Kible yonunu belirlemek icin konum gereklidir.';

  @override
  String get paTitle => 'Namaz Alarmı';

  @override
  String get paHowItWorks => 'Alarm nasıl çalışır?';

  @override
  String get paTahajjudAlarm => 'Tehecüd Alarmı';

  @override
  String get paSabahAlarm => 'Sabah Alarmı';

  @override
  String get paPresetLastThird => 'Gecenin üçte biri';

  @override
  String get paPresetLastThirdSubtitle => 'Tavsiye edilen kalkış';

  @override
  String get paPresetLastSixth => 'Gecenin altıda biri';

  @override
  String get paPresetLastSixthSubtitle => 'Kısa tehecüd / en geç kalkış';

  @override
  String get paBadgeMostVirtuous => 'EN FAZİLETLİ VAKİT';

  @override
  String get paCustomTime => 'Özel saat';

  @override
  String paRangeBetween(String start, String end) {
    return '$start – $end arası';
  }

  @override
  String get paSelect => 'Seç';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return 'Şuruk $shuruq · en geç $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return 'Şuruktan $minutes dk önce';
  }

  @override
  String paMinutesBeforeFajr(int minutes) {
    return 'Fecirden $minutes dk önce';
  }

  @override
  String paTahajjudFajrInfo(String fajr) {
    return 'Fecir $fajr';
  }

  @override
  String get paSaved => 'Alarm ayarların kaydedildi.';

  @override
  String get paSave => 'Kaydet';

  @override
  String paClampedNotice(String time) {
    return 'Seçtiğin saat izin verilen aralığa çekildi: $time';
  }

  @override
  String get paTooShortTahajjud =>
      'Bu gece çok kısa; özel tehecüd saati ayarlanamıyor.';

  @override
  String get paTooShortSabah =>
      'Fecir ile Şuruk arası çok kısa; özel saat ayarlanamıyor.';

  @override
  String get paNeedLocation => 'Önce konumu belirle, sonra alarm kurabilirsin.';

  @override
  String get paGuideTitle => 'Alarm Rehberi';

  @override
  String get paGuideIntro =>
      'Gece, akşam ezanından sabah ezanına kadar sürer ve dilimlere ayrılır. Alarm seni doğru dilimde uyandırır.';

  @override
  String get paNightJourney => 'Gecenin Yolculuğu';

  @override
  String get paMarkerEvening => 'Akşam';

  @override
  String get paMarkerFajr => 'Fecir';

  @override
  String get paGuideAlarmTeaser =>
      'Erteleme, yürüme görevi, acil uyarı ve fecir devri';

  @override
  String get paAlarmBlock1Heading => 'Yürüyerek kapat';

  @override
  String get paAlarmBlock1Body =>
      'Alarmı durdurmak için gerçekten kalkıp birkaç adım yürümen gerekir. Tek sallama veya ekranı açmak yeterli değildir. Bu modül yalnızca kalktığını doğrular; namaz tespiti yapmaz.';

  @override
  String get paAlarmBlock2Heading => 'Akıllı erteleme';

  @override
  String get paAlarmBlock2Body =>
      'Vakit daraldıkça erteleme süresi kısalır; üç ertelemeden sonra yalnızca 1 dakikalık aralarla çalar. Son 10 dakikada erteleme tamamen kapanır.';

  @override
  String get paAlarmBlock3Heading => 'Acil uyarı';

  @override
  String get paAlarmBlock3Body =>
      'Son dakikalara gelindiğinde hâlâ yataktaysan, alarm en yüksek seviyeye çıkar ve seni kesin uyandıracak şekilde uyarır.';

  @override
  String get paAlarmBlock4Heading => 'Fecir devri';

  @override
  String get paAlarmBlock4Body =>
      'Fecir girince tehecüd döngüsü kapanır ve kontrol sabah alarmına geçer.';

  @override
  String get paRingTahajjudHeadline => 'Tehecüd vakti';

  @override
  String get paRingSabahHeadline => 'Sabah namazı';

  @override
  String paRingTimeToFajr(String time) {
    return 'Fecire kalan: $time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return 'Şuruka kalan: $time';
  }

  @override
  String get paRingEmergency => 'ACİL: Vakit doluyor, hâlâ yatıyorsun!';

  @override
  String get paRingWalkToStop => 'Alarmı kapatmak için yürü';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total adım';
  }

  @override
  String get paRingNotShake => 'Tek sallama veya ekranı açmak yeterli değil.';

  @override
  String get paRingSnooze => 'Ertele';

  @override
  String get paRingSnoozeShort => 'Ertele (1 dk)';

  @override
  String get paRingSnoozeOff => 'Erteleme kapalı';

  @override
  String get paRingSnoozeDenied =>
      'Vakit daraldı — erteleme kapalı. Lütfen kalk ve yürü.';

  @override
  String get paNotifChannelDesc => 'Tehecüd ve sabah namazı alarmları';

  @override
  String get paNotifTahajjudBody =>
      'Kalk — gece namazı için vakit var. Kapatmak için yürü.';

  @override
  String get paNotifSabahBody =>
      'Şuruka az kaldı. Sabah namazına kalk; kapatmak için yürü.';

  @override
  String get paMissedTahajjud => 'Tehecüdü kaçırdın, sabaha uyanıksın.';

  @override
  String get paSettingsSubtitle =>
      'Tehecüd ve sabah için seni yataktan kaldıran alarm';

  @override
  String get paSettingsHowItWorksSubtitle =>
      'Gece bölünmesi, yürüme görevi ve fecir devri';

  @override
  String get paRepeat => 'Tekrar';

  @override
  String get paEveryDay => 'Her gün';

  @override
  String get paRequireWalk => 'Yürüyerek kapat';

  @override
  String get paRequireWalkSubtitle => 'Birkaç adım yürüyerek yataktan kalk';

  @override
  String get paRingDismiss => 'Kapat';

  @override
  String get paDemoTitle => 'Alarmı dene';

  @override
  String get paDemoSubtitle =>
      'Bu cihazda çalıştığını görmek için tek seferlik bir alarm kur';

  @override
  String get paDemoIn10s => '10 sn sonra';

  @override
  String get paDemoIn1m => '1 dk sonra';

  @override
  String get paDemoScheduled =>
      'Test alarmı kuruldu. Ekranı kilitle — birazdan çalacak.';

  @override
  String get paAlarmSound => 'Alarm sesi';

  @override
  String get paSoundClassic => 'Klasik';

  @override
  String get paSoundChime => 'Çan';

  @override
  String get paSoundPulse => 'Nabız';

  @override
  String get paSoundMarimba => 'Marimba';

  @override
  String get paSoundDigital => 'Dijital';

  @override
  String get paSoundKalimba => 'Kalimba';

  @override
  String get paSoundHarp => 'Arp';

  @override
  String get paSoundBirdsong => 'Kuş sesi';

  @override
  String get paSoundGentle => 'Yumuşak uyanış';

  @override
  String get paSoundRipple => 'Dalga';

  @override
  String get paSoundLoud => 'Güçlü';

  @override
  String get paGaitUnavailable => 'Adım algılanamıyor — elle kapat';

  @override
  String get premium => 'Premium';

  @override
  String get premiumSubtitle =>
      'Uygulamaya destek olun — tüm özellikler herkes için ücretsiz kalır.';

  @override
  String get premiumExplanation =>
      'Digital Minaret tamamen ücretsizdir: reklam yok, kilitli özellik yok — ve hep böyle kalacak. Premium hiçbir şeyin kilidini açmaz. Aboneliğiniz sunucu, bakım ve geliştirme maliyetlerine katkı sağlar; teşekkür olarak Destekçi rozeti kazanırsınız.';

  @override
  String premiumPerYear(String price) {
    return '$price / yıl';
  }

  @override
  String get premiumJoin => 'Premium\'a Katıl';

  @override
  String get premiumActiveTitle => 'Bir Destekçisiniz';

  @override
  String get premiumActiveMessage =>
      'Digital Minaret\'e destek olduğunuz için teşekkürler. Katkınız sunucu ve geliştirme maliyetlerini karşılıyor ve uygulamanın herkes için ücretsiz kalmasını sağlıyor.';

  @override
  String get supporterBadge => 'Destekçi';

  @override
  String get restorePurchases => 'Satın Alımları Geri Yükle';

  @override
  String get restoreDone => 'Satın alımlarınız geri yüklendi.';

  @override
  String get restoreNone => 'Önceki bir satın alım bulunamadı.';

  @override
  String get manageSubscription => 'Aboneliği Yönet';

  @override
  String get premiumUnavailable =>
      'Premium şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyin.';

  @override
  String get premiumLegal =>
      'Yıllık olarak yenilenir. Mağaza hesap ayarlarınızdan istediğiniz zaman iptal edebilirsiniz.';

  @override
  String get termsOfUse => 'Kullanım Koşulları (EULA)';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get rateCardBody =>
      'Digital Minaret reklamsız ve ücretsiz. Mağazaya yazacağınız birkaç kelime, başkalarının da uygulamayı bulmasına yardım eder.';

  @override
  String get rateCardButton => 'Yorum Yaz';

  @override
  String get premiumPromptBody =>
      'Digital Minaret tamamen ücretsizdir ve her zaman öyle kalacak — Premium hiçbir yeni özelliğin kilidini açmaz. Sunucu, bakım ve bu tür faydalı uygulamaların geliştirilmesine gönüllü katkıda bulunmak isterseniz, Premium destekçisi olmak küçük ve isteğe bağlı bir yardım yoludur. Hiçbir baskı yok — uygulamayı kullandığınız için zaten teşekkür ederiz.';

  @override
  String get premiumPromptCta => 'Premium\'a Göz At';

  @override
  String get paPrayerTimesAlarm => 'Vakit alarmları';

  @override
  String get paPrayerTimesAlarmSubtitle =>
      'İsteğe bağlı: seçtiğin vakitlerde normal bir alarm. Yürümek gerekmez.';

  @override
  String get paPrayerAlarmLead => 'Çalma zamanı';

  @override
  String get paPrayerAlarmOnTime => 'Vaktinde';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return '$prayer vakti';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayer vaktine $minutes dk';
  }

  @override
  String get paAlarmKitDenied =>
      'Kaydedildi. Sessiz modda da çalması için Ayarlar\'dan Digital Minaret\'e Alarmlar izni ver.';

  @override
  String get paEdit => 'Düzenle';

  @override
  String get paAutoSave => 'Değişiklikler otomatik kaydedilir';

  @override
  String get paNoPrayersPicked => 'Vakit seçilmedi';

  @override
  String get paRingDhikrToStop => 'Kapatmak için zikir çek';

  @override
  String get paDhikrTapHint => 'Her söyleyişte ekrana dokun';

  @override
  String paDhikrPace(int count) {
    return 'Acele yok · 10 saniyede en fazla $count';
  }

  @override
  String get paDhikrTooFast =>
      'Çok hızlı dokundun, sayaç sıfırlandı. Her dokunuşta zikri söyle.';

  @override
  String get paDhikrDoneTitle => 'Allah kabul etsin';

  @override
  String get paDhikrDoneBody => 'Alarm sustu. Namazın hayırlı olsun.';

  @override
  String get paDhikrQurbTitle => 'Bu sayaç Qurb\'dan';

  @override
  String get paDhikrQurbBody =>
      'Gün boyu zikirlerin ve hedeflerin için Qurb\'u dene.';

  @override
  String get paDhikrQurbButton => 'İndir';

  @override
  String get paDhikrClose => 'Kapat';

  @override
  String get paMissionTitle => 'Alarm nasıl kapansın?';

  @override
  String get paMissionNone => 'Normal';

  @override
  String get paMissionNoneSub => 'Dokun ve kapat, erteleme açık';

  @override
  String get paMissionWalk => 'Yürüyerek';

  @override
  String get paMissionDhikr => 'Zikirle';

  @override
  String get paMissionDhikrSub =>
      'Her seferinde rastgele bir zikri say (33–129)';

  @override
  String get paMissionSink => 'Lavabo';

  @override
  String get paMissionSinkSub => 'Lavabonun fotoğrafı ve su sesiyle';

  @override
  String get paMissionSoon => 'Yakında';

  @override
  String get paDhikrMeaning1 =>
      'Allah\'ı hamd ile tesbih ederim; yüce Allah\'ı tesbih ederim.';

  @override
  String get paDhikrMeaning2 =>
      'Senden başka ilah yoktur, seni tenzih ederim; ben gerçekten zalimlerden oldum. (Enbiyâ 87)';

  @override
  String get paDhikrMeaning3 => 'Allah\'tan başka ilah yoktur.';

  @override
  String get paDhikrMeaning4 => 'Allah\'ım, efendimiz Muhammed\'e salât eyle.';

  @override
  String get paDhikrMeaning5 => 'Allah\'tan bağışlanma dilerim.';

  @override
  String get paDhikrMeaning6 => 'Allah\'ı her türlü eksiklikten tenzih ederim.';

  @override
  String get paDhikrMeaning7 => 'Hamd Allah\'a mahsustur.';

  @override
  String get paDhikrMeaning8 => 'Allah en büyüktür.';

  @override
  String get paDhikrMeaning9 => 'Ey lütfu sonsuz olan Allah.';

  @override
  String get paDhikrMeaning10 => 'Namaz uykudan hayırlıdır.';

  @override
  String get paSuggestCardTitle => 'Namaza kalkmak için bir yöntemin mi var?';

  @override
  String get paSuggestCardBody =>
      'Öner; beğenilen fikirler alarmı kapatmanın yeni yolları olabilir.';

  @override
  String get paSuggestTitle => 'Yöntem öner';

  @override
  String get paSuggestIntro =>
      'Namaza kalkmana ne yardım ediyor? Bizimle paylaş. Birçok kişiye işe yarayan fikirler alarmı kapatmanın yeni yolları olabilir.';

  @override
  String get paSuggestKindLabel => 'Ne tür bir yöntem?';

  @override
  String get paSuggestKindTask => 'Görev';

  @override
  String get paSuggestKindSound => 'Ses';

  @override
  String get paSuggestKindHabit => 'Alışkanlık';

  @override
  String get paSuggestKindOther => 'Diğer';

  @override
  String get paSuggestMethodLabel => 'Yöntemin (tek cümle)';

  @override
  String get paSuggestMethodHint => 'ör. Alarmı kapatmadan önce abdest almak';

  @override
  String get paSuggestDetailsLabel => 'Nasıl işliyor? (isteğe bağlı)';

  @override
  String get paSuggestNameLabel => 'Adın (isteğe bağlı)';

  @override
  String get paSuggestSend => 'Göndermek için e-postayı aç';

  @override
  String get paSuggestNote =>
      'E-posta uygulaman her şey doldurulmuş olarak açılır; orada Gönder\'e dokunman yeterli.';

  @override
  String get paRingSinkToStop => 'Durdurmak için lavaboya git';

  @override
  String get paSinkSetupTitle => 'Lavabon';

  @override
  String get paSinkSetupIntro =>
      'Abdest aldığın lavabonun 3 fotoğrafını çek. Alarm çalınca onu yeniden çekip suyu akıtacaksın.';

  @override
  String get paSinkShot1 => 'Işık açık, karşıdan';

  @override
  String get paSinkShot2 => 'Bir adım yandan';

  @override
  String get paSinkShot3 => 'Loş ışıkta, gece gibi';

  @override
  String get paSinkTapToShoot => 'Çekmek için dokun';

  @override
  String get paSinkPrivacy =>
      'Musluk ve lavabo kadrajda olsun. Fotoğraflar telefonundan çıkmaz.';

  @override
  String get paSinkSave => 'Kaydet';

  @override
  String get paSinkChange => 'Lavabo fotoğrafları · Değiştir';

  @override
  String get paSinkTryTitle => 'Alarmdan önce dene';

  @override
  String get paSinkTryPhoto => 'Fotoğrafı dene';

  @override
  String get paSinkTryWater => 'Su sesini dene';

  @override
  String get paSinkTryMatch => 'Bu senin lavabon';

  @override
  String get paSinkTryNoMatch => 'Bu, lavabona benzemiyor';

  @override
  String paSinkScore(String score, String limit) {
    return 'Fark $score · sınır $limit';
  }

  @override
  String paSinkWaterLevel(int percent) {
    return 'Su sesi: %$percent';
  }

  @override
  String get paSinkCameraDenied =>
      'Kamera izni kapalı. Ayarlar › Digital Minaret\'ten aç.';

  @override
  String get paSinkMicDenied =>
      'Mikrofon izni kapalı, su sesi duyulamıyor. Ayarlar › Digital Minaret\'ten aç.';

  @override
  String get paSinkNotSetUp =>
      'Lavabo fotoğrafları yok; bu alarm dokunarak kapanır.';

  @override
  String paSinkStep(int n) {
    return 'Adım $n/2';
  }

  @override
  String get paSinkGoTitle => 'Lavaboya git, suyu aç';

  @override
  String get paSinkGoBody =>
      'Sonra lavaboyu kayıtlı fotoğraflardaki açıdan çek.';

  @override
  String get paSinkOpenCamera => 'Kamerayı aç';

  @override
  String get paSinkChecking => 'Bakılıyor…';

  @override
  String get paSinkNoMatch =>
      'Bu, lavabona benzemiyor. Kayıtlı fotoğraflardaki açıdan yeniden dene.';

  @override
  String get paSinkSkipPhoto => 'Fotoğraf olmuyor mu? Su adımına geç';

  @override
  String get paSinkRecognized => 'Lavabo tanındı';

  @override
  String get paSinkListening => 'Akan su dinleniyor…';

  @override
  String get paSinkListeningBody =>
      'Telefonu musluğa yakın tut. Dinlerken alarm susar.';

  @override
  String get paSinkNoWater => 'Su sesini duyamadım. Musluğu biraz daha aç.';

  @override
  String get paSinkListenAgain => 'Yeniden dinle';

  @override
  String get paSinkDoneTitle => 'Su akıyor';

  @override
  String get paSinkDoneBody =>
      'Alarm kapandı. Abdestini al; namaz seni bekliyor.';

  @override
  String get homeLayout => 'Ana ekran';

  @override
  String get homeLayoutPickerTitle => 'Ana ekranını seç';

  @override
  String get homeLayoutNextFocus => 'Önce sıradaki vakit';

  @override
  String get homeLayoutNextFocusDesc =>
      'Sıradaki vakit büyük; içinde bulunduğun vakit üstte küçük.';

  @override
  String get homeLayoutCurrentFocus => 'Önce şu anki vakit';

  @override
  String get homeLayoutCurrentFocusDesc =>
      'İçinde bulunduğun vakit büyük; sıradaki vakit altta küçük.';

  @override
  String get homeLayoutClassic => 'Klasik';

  @override
  String get homeLayoutClassicDesc =>
      'İlk tasarım: şu anki vakit büyük, sıradaki tek satırda.';

  @override
  String get homeLayoutAllTimes => 'Tüm vakitler tek ekranda';

  @override
  String get homeLayoutAllTimesDesc =>
      'Bütün vakitler tek ekranda, kaydırma yok.';

  @override
  String get homeLayoutSelected => 'Seçili';

  @override
  String get homeLayoutUse => 'Bu düzeni kullan';

  @override
  String get homeLayoutSwipeHint => 'Diğer düzenler için kaydır';

  @override
  String get homeLayoutDay => 'Gündüz';

  @override
  String get homeLayoutNight => 'Gece';

  @override
  String get settingOn => 'Açık';

  @override
  String get settingOff => 'Kapalı';

  @override
  String get holyDayThreeMonths => 'Üç Ayların Başlangıcı';

  @override
  String get holyDayRegaib => 'Regaib Kandili';

  @override
  String get holyDayMirac => 'Miraç Kandili';

  @override
  String get holyDayBerat => 'Berat Kandili';

  @override
  String get holyDayRamadanStart => 'Ramazan\'ın İlk Günü';

  @override
  String get holyDayKadir => 'Kadir Gecesi';

  @override
  String get holyDayEidFitr => 'Ramazan Bayramı';

  @override
  String get holyDayEidAdha => 'Kurban Bayramı';

  @override
  String get holyDayHijriNewYear => 'Hicrî Yılbaşı';

  @override
  String get holyDayAshura => 'Aşure Günü';

  @override
  String get holyDayMevlid => 'Mevlid Kandili';

  @override
  String holyDayNightOf(String date) {
    return '$date gecesi';
  }

  @override
  String get holyDayGreetKandil => 'Kandilin mübarek olsun';

  @override
  String get holyDayGreetKadir => 'Kadir Gecen mübarek olsun';

  @override
  String get holyDayGreetRamadan => 'Ramazan\'ın mübarek olsun';

  @override
  String get holyDayGreetEid => 'Bayramın mübarek olsun';

  @override
  String get holyDayGreetNewYear => 'Yeni hicrî yılın hayırlı olsun';

  @override
  String get holyDayGreetAshura => 'Aşure günün hayırlı olsun';

  @override
  String get holyDayGreetThreeMonths => 'Üç ayların hayırlı olsun';

  @override
  String get holyDayBodyNight =>
      'Bu gece kendine birkaç dakika ayır: birkaç rekât namaz, içten bir dua, biraz tefekkür.';

  @override
  String get holyDayBodyDay =>
      'Bugün kalbine birkaç dakika ayır: birkaç rekât namaz, içten bir dua, biraz tefekkür.';

  @override
  String get holyDayThreeMonthsBegan =>
      'Bugün üç aylar başladı: Receb, Şaban ve Ramazan.';

  @override
  String get holyDayContinue => 'Devam';

  @override
  String get holyDaySetNightAlarm => 'Bu gece için alarm kur';

  @override
  String holyDayNotifTonight(String name) {
    return 'Bu gece $name';
  }

  @override
  String get imsakiyeTitle => 'İmsakiye';

  @override
  String imsakiyeRamadanYear(int year) {
    return 'Ramazan $year';
  }

  @override
  String imsakiyeDayOf(int day) {
    return 'Ramazan\'ın $day. günü';
  }

  @override
  String get imsakiyeUntilImsak => 'İmsaka kalan';

  @override
  String get imsakiyeUntilIftar => 'İftara kalan';

  @override
  String imsakiyeUntilRamadan(int days) {
    return 'Ramazan\'a $days gün';
  }

  @override
  String imsakiyeStarts(String date) {
    return '$date başlıyor';
  }

  @override
  String get imsakiyeImsak => 'İmsak';

  @override
  String get imsakiyeIftar => 'İftar';

  @override
  String get imsakiyeColDay => 'Gün';

  @override
  String get imsakiyeAccepted => 'Allah kabul etsin';

  @override
  String get sahurAlarmTitle => 'Sahur alarmı';

  @override
  String get sahurAlarmSubtitle =>
      'Ramazan boyunca her gece, imsaktan önce çalar.';

  @override
  String sahurAlarmNext(String when) {
    return 'Sıradaki: $when';
  }

  @override
  String get sahurLeadTitle => 'İmsaktan ne kadar önce?';

  @override
  String sahurLeadMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get sahurRingHeadline => 'Sahur Vakti';

  @override
  String sahurRingTimeToImsak(String time) {
    return 'İmsaka kalan: $time';
  }

  @override
  String get sahurNotifBody => 'Sahur için kalkma vakti.';

  @override
  String kadirInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Kadir Gecesi\'ne $days gün',
      one: 'Kadir Gecesi yarın',
    );
    return '$_temp0';
  }

  @override
  String holyDayNotifTomorrow(String name) {
    return 'Yarın $name';
  }

  @override
  String holyDayNotifInDays(String name, int days) {
    return '$days gün sonra $name';
  }
}
