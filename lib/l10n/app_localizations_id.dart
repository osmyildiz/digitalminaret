// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Digital Minaret';

  @override
  String get prayerFajr => 'Subuh';

  @override
  String get prayerSunrise => 'Terbit';

  @override
  String get prayerDhuhr => 'Dzuhur';

  @override
  String get prayerAsr => 'Ashar';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isya';

  @override
  String get prayerJumuah => 'Jumat';

  @override
  String get prayerIftar => 'Buka Puasa';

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
  String get suhoorEnds => 'SAHUR BERAKHIR';

  @override
  String get iftarTime => 'WAKTU BUKA PUASA';

  @override
  String get upNext => 'Berikutnya';

  @override
  String get tomorrow => 'besok';

  @override
  String get nowLabel => 'Sekarang';

  @override
  String timeRemaining(String time) {
    return 'dalam $time';
  }

  @override
  String get unknown => 'Tidak diketahui';

  @override
  String get welcome => 'Selamat Datang';

  @override
  String get welcomeSubtitle =>
      'Atur lokasi, metode perhitungan, dan mazhab untuk memulai dengan jadwal sholat yang akurat.';

  @override
  String get continueButton => 'Lanjutkan';

  @override
  String get getStarted => 'Mulai';

  @override
  String get close => 'Tutup';

  @override
  String get ok => 'OK';

  @override
  String get notNow => 'Nanti Saja';

  @override
  String get submit => 'Kirim';

  @override
  String get cancel => 'Batal';

  @override
  String get download => 'Unduh';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get settings => 'Pengaturan';

  @override
  String get stepLocation => '1. Lokasi';

  @override
  String get useCurrentLocation => 'Gunakan Lokasi Saat Ini';

  @override
  String get locationPurpose =>
      'Lokasi Anda digunakan untuk menghitung jadwal sholat dan arah kiblat. Anda juga bisa memasukkan kota sendiri.';

  @override
  String get enterLocation => 'Masukkan Lokasi';

  @override
  String get searchLocation => 'Cari Lokasi';

  @override
  String get cityOrAddress => 'Kota atau alamat';

  @override
  String get noLocationSelected => 'Lokasi belum dipilih';

  @override
  String locationSetTo(String cityName) {
    return 'Lokasi diatur ke $cityName. Jadwal sholat diperbarui.';
  }

  @override
  String get locationUpdated =>
      'Lokasi diperbarui dan jadwal sholat disegarkan.';

  @override
  String get unableToGetLocation =>
      'Tidak dapat memperoleh lokasi. Coba cari secara manual.';

  @override
  String get stepCalculationMethod => '2. Metode Perhitungan';

  @override
  String get stepAsrMadhab => '3. Mazhab Ashar';

  @override
  String get stepFullAdhanPack => '4. Paket Adzan Lengkap';

  @override
  String get adhanPackNote =>
      'Adzan notifikasi tetap 30 detik. Pilihan ini digunakan untuk adzan lengkap saat Anda mengetuk notifikasi.';

  @override
  String get methodIsna => 'Amerika Utara (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'Rabithah Alam Islami';

  @override
  String get methodTurkeyDiyanet => 'Türkiye Diyanet';

  @override
  String get methodEgyptian => 'Mesir';

  @override
  String get methodKarachi => 'Karachi (UISC)';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Mekah)';

  @override
  String get methodDubai => 'Dubai (Wilayah Teluk)';

  @override
  String get methodSingapore => 'Singapura / Asia Tenggara';

  @override
  String get methodTehran => 'Teheran (Iran)';

  @override
  String get methodFranceUoif => 'Prancis (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'Non-Hanafi';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get asrMadhab => 'Mazhab Ashar';

  @override
  String get madhabNonHanafiHint => 'Syafi\'i, Maliki, Hanbali';

  @override
  String get asrMadhabNote =>
      'Pada Hanafi, Asar mulai lebih lambat (saat bayangan benda dua kali panjangnya); mazhab lain lebih awal (bayangan = panjang benda). Diyanet dan sebagian besar dunia memakai Non-Hanafi.';

  @override
  String get madhabHanafiConfirmTitle => 'Asar Hanafi';

  @override
  String get madhabHanafiConfirmBody =>
      'Dalam mazhab Hanafi, waktu Asar dimulai sekitar satu jam lebih lambat dibanding mazhab lain. Sebagian besar jadwal resmi — termasuk Diyanet — memakai Asar standar (Non-Hanafi), sehingga dengan Hanafi waktu Asar Anda terlihat lebih lambat dari jadwal tersebut. Tetap gunakan Asar Hanafi?';

  @override
  String get madhabHanafiConfirmAccept => 'Gunakan Hanafi';

  @override
  String get highLatitudeRule => 'Aturan Lintang Tinggi';

  @override
  String get highLatitudeRuleNote =>
      'Hanya memengaruhi Subuh dan Isya saat musim panas di lintang utara (mis. Eropa Utara), ketika senja sejati mungkin tidak terjadi. Biarkan Otomatis kecuali masjid setempat berbeda.';

  @override
  String get hlrAuto => 'Otomatis (disarankan)';

  @override
  String get hlrAutoHint => 'Aturan terbaik untuk metode Anda';

  @override
  String get hlrAngle => 'Berdasarkan sudut';

  @override
  String get hlrAngleHint => 'Proporsional dengan malam pendek';

  @override
  String get hlrSeventh => 'Sepertujuh malam';

  @override
  String get hlrSeventhHint => '1/7 malam tetap';

  @override
  String get hlrMidnight => 'Tengah malam';

  @override
  String get hlrMidnightHint => 'Pertengahan magrib dan subuh';

  @override
  String get hlrNearestDay => 'Diyanet';

  @override
  String get hlrNearestDayHint => 'Estimasi Diyanet lintang tinggi';

  @override
  String get timeFormat => 'Format Waktu';

  @override
  String get tfSystem => 'Otomatis (perangkat)';

  @override
  String get tfH12 => '12 jam (AM/PM)';

  @override
  String get tfH24 => '24 jam';

  @override
  String get advancedSettings => 'Lanjutan';

  @override
  String get fineTuneTitle => 'Penyetelan halus (mnt)';

  @override
  String get fineTuneNote =>
      'Geser tiap waktu beberapa menit agar cocok dengan masjid atau jadwal setempat.';

  @override
  String get scrollForAllTimes => 'Semua waktu salat di bawah';

  @override
  String get location => 'Lokasi';

  @override
  String get calculation => 'Perhitungan';

  @override
  String get notifications => 'Notifikasi';

  @override
  String get adhanAudio => 'Audio Adzan';

  @override
  String get supportAndTrust => 'Dukungan & Kepercayaan';

  @override
  String get permissionNeeded => 'Izin Diperlukan';

  @override
  String get pleaseAllowNotifications =>
      'Silakan izinkan notifikasi di Pengaturan iPhone.';

  @override
  String get fullAdhanOnNotificationTap =>
      'Adzan lengkap saat mengetuk notifikasi';

  @override
  String get playDuaAfterAdhan => 'Putar doa setelah adzan';

  @override
  String get lockScreenTimeline => 'Linimasa salat di layar kunci';

  @override
  String get whatsNewTitle => 'Yang Baru';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'Linimasa salat di layar kunci: lihat salat hari ini sekilas di layar kunci dan Dynamic Island. Anda bisa menonaktifkannya kapan saja di Pengaturan → Linimasa salat di layar kunci.';

  @override
  String get whatsNewLockStepTitle => 'Di layar kunci';

  @override
  String get whatsNewLockStepBody =>
      'Hari salatmu dalam sekejap: salat saat ini, linimasa, dan hitung mundur langsung ke salat berikutnya. Tetap diperbarui saat ponsel terkunci.';

  @override
  String get whatsNewSettingsStepTitle => 'Matikan kapan saja';

  @override
  String get whatsNewSettingsStepBody =>
      'Buka Pengaturan dan matikan \"Linimasa salat di layar kunci\" jika kamu tidak ingin aktivitas ini di layar kunci.';

  @override
  String get whatsNewNext => 'Berikutnya';

  @override
  String get whatsNewGotIt => 'Mengerti';

  @override
  String adhanPackLabel(String packName) {
    return 'Paket Adzan: $packName';
  }

  @override
  String get adhanPacks => 'Paket Adzan';

  @override
  String get downloadAdhanPack => 'Unduh Paket Adzan';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return '$packName akan diunduh ke perangkat Anda. Lanjutkan?';
  }

  @override
  String get downloadingAdhanPack => 'Mengunduh paket adzan...';

  @override
  String downloadFailed(String error) {
    return 'Unduhan gagal: $error';
  }

  @override
  String packDownloaded(String packName) {
    return '$packName telah diunduh.';
  }

  @override
  String get sendFeedback => 'Kirim Masukan';

  @override
  String get sendFeedbackSubtitle => 'Buka formulir singkat';

  @override
  String get widgetSetup => 'Pengaturan Widget';

  @override
  String get widgetSetupSubtitle =>
      'Cara menambahkan dan menyegarkan widget layar utama.';

  @override
  String get privacyNotes => 'Catatan Privasi';

  @override
  String get privacyNotesSubtitle =>
      'Baca bagaimana data ditangani di perangkat.';

  @override
  String get qurbTileTitle => 'Qurb: Dzikir dan Tasbih';

  @override
  String get qurbTileSubtitle =>
      'Aplikasi kami yang lain untuk dzikir dan tasbih';

  @override
  String get thankYouForUsing =>
      'Terima kasih telah menggunakan Digital Minaret.';

  @override
  String get appAlwaysFree =>
      'Aplikasi ini akan selalu bebas iklan dan gratis digunakan.';

  @override
  String get rateDigitalMinaret => 'Beri Nilai Digital Minaret';

  @override
  String get couldNotOpenLink => 'Tidak dapat membuka tautan di perangkat ini.';

  @override
  String couldNotPlayPreview(String error) {
    return 'Tidak dapat memutar pratinjau adzan: $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return 'Notifikasi tidak dapat dijadwalkan sepenuhnya: $error';
  }

  @override
  String couldNotContinue(String error) {
    return 'Tidak dapat melanjutkan. Silakan coba lagi. ($error)';
  }

  @override
  String get hadithOfTheDay => 'Hadis Hari Ini';

  @override
  String get ramadanDua => 'Doa Ramadan';

  @override
  String get verseFromQuran => 'Ayat dari Al-Quran';

  @override
  String get hadithBody =>
      'Bulan Ramadan telah datang kepada kalian, bulan yang penuh berkah di mana Allah mewajibkan kalian berpuasa. (Nasa\'i)';

  @override
  String get duaBody =>
      'Ya Allah, aku memohon kepada-Mu cinta-Mu, dan cinta orang-orang yang mencintai-Mu, dan amalan-amalan yang mendekatkanku kepada cinta-Mu.';

  @override
  String get verseBody =>
      'Wahai orang-orang yang beriman, diwajibkan atas kamu berpuasa sebagaimana diwajibkan atas orang-orang sebelum kamu agar kamu bertakwa. (Al-Baqarah 2:183)';

  @override
  String get purchaseDidNotComplete => 'Pembelian tidak selesai.';

  @override
  String get thankYou => 'Terima Kasih';

  @override
  String get feedbackSubject => 'Masukan untuk Digital Minaret';

  @override
  String get mailCouldNotBeOpened => 'Aplikasi email tidak dapat dibuka.';

  @override
  String get openMailApp => 'Buka Aplikasi Email';

  @override
  String get subject => 'Subjek';

  @override
  String get yourFeedback => 'Masukan Anda';

  @override
  String get feedbackHint =>
      'Ini akan membuka aplikasi email bawaan Anda dengan kolom yang sudah terisi.';

  @override
  String get privacyNoAccountRequired => 'Tidak perlu akun';

  @override
  String get privacyNoAccountBody =>
      'Anda dapat menggunakan aplikasi tanpa membuat akun atau membagikan data profil pribadi.';

  @override
  String get privacyLocationOnDevice => 'Lokasi tetap di perangkat';

  @override
  String get privacyLocationBody =>
      'Lokasi hanya digunakan untuk menghitung jadwal sholat dan disimpan secara lokal di ponsel Anda.';

  @override
  String get privacyNoAds => 'Tanpa iklan, tanpa pelacak';

  @override
  String get privacyNoAdsBody =>
      'Aplikasi ini tidak memiliki SDK iklan dan tidak ada pelacakan analitik secara bawaan.';

  @override
  String get privacyNotificationsLocal => 'Notifikasi bersifat lokal';

  @override
  String get privacyNotificationsBody =>
      'Notifikasi sholat dijadwalkan dan dipicu langsung di perangkat.';

  @override
  String get privacyFeedbackOptIn => 'Masukan bersifat opsional';

  @override
  String get privacyFeedbackBody =>
      'Jika Anda mengetuk masukan, aplikasi email bawaan Anda akan terbuka. Tidak ada yang dikirim secara otomatis.';

  @override
  String get widgetSetupTitle => 'Pengaturan Widget';

  @override
  String get widgetLiveTitle => 'Widget Langsung';

  @override
  String get widgetLiveBody =>
      'Widget menampilkan sholat saat ini, sholat berikutnya, dan waktu tersisa. Data diperbarui saat aplikasi menghitung/menyinkronkan jadwal sholat, dan lini masa disegarkan setiap menit.';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'Tekan lama Layar Utama > + > Digital Minaret > pilih ukuran > Tambah Widget.\nJika tidak muncul setelah pembaruan: hapus widget, buka aplikasi sekali, lalu tambahkan kembali.';

  @override
  String get widgetAndroidTitle => 'Android';

  @override
  String get widgetAndroidBody =>
      'Tekan lama Layar Utama > Widget > Digital Minaret.\nJika tidak diperbarui: hapus/tambahkan kembali widget dan buka aplikasi sekali untuk mengirim waktu terbaru.';

  @override
  String get widgetTypographyTitle => 'Tipografi';

  @override
  String get widgetTypographyBody =>
      'Tipografi widget diselaraskan dengan gaya aplikasi (Cinzel + Manrope) di iOS maupun Android.';

  @override
  String get language => 'Bahasa';

  @override
  String get hijriMuharram => 'Muharram';

  @override
  String get hijriSafar => 'Safar';

  @override
  String get hijriRabiAwwal => 'Rabiul Awal';

  @override
  String get hijriRabiThani => 'Rabiul Akhir';

  @override
  String get hijriJumadaAwwal => 'Jumadil Awal';

  @override
  String get hijriJumadaThani => 'Jumadil Akhir';

  @override
  String get hijriRajab => 'Rajab';

  @override
  String get hijriShaaban => 'Syakban';

  @override
  String get hijriRamadan => 'Ramadhan';

  @override
  String get hijriShawwal => 'Syawal';

  @override
  String get hijriDhuAlQadah => 'Dzulkaidah';

  @override
  String get hijriDhuAlHijjah => 'Dzulhijjah';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return '$day $month $year H';
  }

  @override
  String get eidAlFitr => 'Shalat Idul Fitri';

  @override
  String get eidAlAdha => 'Shalat Idul Adha';

  @override
  String get qibla => 'Kiblat';

  @override
  String get towardsTheQibla => 'ARAH KIBLAT';

  @override
  String get compassNotAvailable =>
      'Sensor kompas tidak tersedia di perangkat ini.';

  @override
  String get locationRequiredForQibla =>
      'Lokasi diperlukan untuk menentukan arah kiblat.';

  @override
  String get paTitle => 'Alarm Salat';

  @override
  String get paHowItWorks => 'Bagaimana cara kerja alarm?';

  @override
  String get paTahajjudAlarm => 'Alarm Tahajud';

  @override
  String get paSabahAlarm => 'Alarm Subuh';

  @override
  String get paPresetLastThird => 'Sepertiga malam terakhir';

  @override
  String get paPresetLastThirdSubtitle => 'Waktu bangun yang dianjurkan';

  @override
  String get paPresetLastSixth => 'Seperenam malam terakhir';

  @override
  String get paPresetLastSixthSubtitle =>
      'Tahajud singkat / bangun paling akhir';

  @override
  String get paBadgeMostVirtuous => 'WAKTU PALING UTAMA';

  @override
  String get paCustomTime => 'Waktu khusus';

  @override
  String paRangeBetween(String start, String end) {
    return 'Antara $start dan $end';
  }

  @override
  String get paSelect => 'Pilih';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return 'Terbit matahari $shuruq · paling akhir $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return '$minutes mnt sebelum terbit matahari';
  }

  @override
  String paMinutesBeforeFajr(int minutes) {
    return '$minutes mnt sebelum Subuh';
  }

  @override
  String paTahajjudFajrInfo(String fajr) {
    return 'Subuh $fajr';
  }

  @override
  String get paSaved => 'Pengaturan alarm Anda tersimpan.';

  @override
  String get paSave => 'Simpan';

  @override
  String paClampedNotice(String time) {
    return 'Waktu Anda disesuaikan ke rentang yang diizinkan: $time';
  }

  @override
  String get paTooShortTahajjud =>
      'Malam ini terlalu singkat untuk mengatur waktu Tahajud khusus.';

  @override
  String get paTooShortSabah =>
      'Jarak antara Subuh dan terbit matahari terlalu singkat untuk waktu khusus.';

  @override
  String get paNeedLocation =>
      'Atur lokasi Anda dahulu, lalu Anda bisa mengatur alarm.';

  @override
  String get paGuideTitle => 'Panduan Alarm';

  @override
  String get paGuideIntro =>
      'Malam berlangsung dari azan magrib hingga azan subuh dan dibagi menjadi beberapa bagian. Alarm membangunkan Anda di bagian yang tepat.';

  @override
  String get paNightJourney => 'Perjalanan Malam';

  @override
  String get paMarkerEvening => 'Magrib';

  @override
  String get paMarkerFajr => 'Subuh';

  @override
  String get paGuideAlarmTeaser =>
      'Tunda, tugas berjalan, peringatan darurat, dan serah terima ke Subuh';

  @override
  String get paAlarmBlock1Heading => 'Matikan dengan berjalan';

  @override
  String get paAlarmBlock1Body =>
      'Untuk menghentikan alarm, Anda harus benar-benar bangun dan melangkah beberapa langkah. Sekadar mengguncang atau membuka kunci layar tidak cukup. Modul ini hanya memastikan Anda telah bangun; ia tidak mendeteksi salat.';

  @override
  String get paAlarmBlock2Heading => 'Tunda cerdas';

  @override
  String get paAlarmBlock2Body =>
      'Seiring waktu menyempit, interval tunda memendek; setelah tiga kali tunda, alarm hanya berbunyi dengan interval satu menit. Pada 10 menit terakhir, tunda dinonaktifkan sepenuhnya.';

  @override
  String get paAlarmBlock3Heading => 'Peringatan darurat';

  @override
  String get paAlarmBlock3Body =>
      'Ketika menit-menit terakhir tiba dan Anda masih di tempat tidur, alarm meningkat ke tingkat tertinggi dan memperingatkan Anda dengan cara yang tak bisa diabaikan.';

  @override
  String get paAlarmBlock4Heading => 'Serah terima ke Subuh';

  @override
  String get paAlarmBlock4Body =>
      'Ketika Subuh masuk, siklus Tahajud berakhir dan kendali beralih ke alarm Subuh.';

  @override
  String get paRingTahajjudHeadline => 'Waktu Tahajud';

  @override
  String get paRingSabahHeadline => 'Salat Subuh';

  @override
  String paRingTimeToFajr(String time) {
    return 'Waktu menuju Subuh: $time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return 'Waktu menuju terbit matahari: $time';
  }

  @override
  String get paRingEmergency =>
      'MENDESAK: waktu hampir habis dan Anda masih di tempat tidur!';

  @override
  String get paRingWalkToStop => 'Berjalanlah untuk mematikan alarm';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total langkah';
  }

  @override
  String get paRingNotShake =>
      'Sekadar mengguncang atau membuka kunci layar tidak cukup.';

  @override
  String get paRingSnooze => 'Tunda';

  @override
  String get paRingSnoozeShort => 'Tunda (1 mnt)';

  @override
  String get paRingSnoozeOff => 'Tunda nonaktif';

  @override
  String get paRingSnoozeDenied =>
      'Waktu hampir habis — tunda nonaktif. Silakan bangun dan berjalan.';

  @override
  String get paNotifChannelDesc => 'Alarm Tahajud dan salat Subuh';

  @override
  String get paNotifTahajjudBody =>
      'Bangunlah — masih ada waktu untuk salat malam. Berjalanlah untuk mematikan.';

  @override
  String get paNotifSabahBody =>
      'Terbit matahari sudah dekat. Bangunlah untuk salat Subuh; berjalanlah untuk mematikan.';

  @override
  String get paMissedTahajjud =>
      'Anda melewatkan Tahajud — kini saatnya bangun untuk Subuh.';

  @override
  String get paSettingsSubtitle =>
      'Alarm yang membangunkan Anda dari tempat tidur untuk Tahajud dan Subuh';

  @override
  String get paSettingsHowItWorksSubtitle =>
      'Pembagian malam, tugas berjalan, dan serah terima ke Subuh';

  @override
  String get paRepeat => 'Ulangi';

  @override
  String get paEveryDay => 'Setiap hari';

  @override
  String get paRequireWalk => 'Matikan dengan berjalan';

  @override
  String get paRequireWalkSubtitle =>
      'Bangun dari tempat tidur dengan berjalan beberapa langkah';

  @override
  String get paRingDismiss => 'Matikan';

  @override
  String get paDemoTitle => 'Uji alarm';

  @override
  String get paDemoSubtitle =>
      'Jadwalkan alarm sekali pakai untuk memastikan berfungsi di perangkat ini';

  @override
  String get paDemoIn10s => 'Dalam 10 dtk';

  @override
  String get paDemoIn1m => 'Dalam 1 mnt';

  @override
  String get paDemoScheduled =>
      'Alarm uji disetel. Kunci layar — akan berbunyi sebentar lagi.';

  @override
  String get paAlarmSound => 'Suara alarm';

  @override
  String get paSoundClassic => 'Klasik';

  @override
  String get paSoundChime => 'Lonceng';

  @override
  String get paSoundPulse => 'Denyut';

  @override
  String get paSoundMarimba => 'Marimba';

  @override
  String get paSoundDigital => 'Digital';

  @override
  String get paSoundKalimba => 'Kalimba';

  @override
  String get paSoundHarp => 'Harpa';

  @override
  String get paSoundBirdsong => 'Kicau burung';

  @override
  String get paSoundGentle => 'Bangun lembut';

  @override
  String get paSoundRipple => 'Riak';

  @override
  String get paSoundLoud => 'Keras';

  @override
  String get paGaitUnavailable => 'Langkah tak terdeteksi — matikan manual';

  @override
  String get premium => 'Premium';

  @override
  String get premiumSubtitle =>
      'Dukung aplikasi — semua fitur tetap gratis untuk semua orang.';

  @override
  String get premiumExplanation =>
      'Digital Minaret sepenuhnya gratis: tanpa iklan dan tanpa fitur terkunci — dan akan tetap begitu. Premium tidak membuka apa pun. Langganan Anda membantu menutupi biaya server, pemeliharaan, dan pengembangan — dan Anda menerima lencana Pendukung sebagai ucapan terima kasih.';

  @override
  String premiumPerYear(String price) {
    return '$price / tahun';
  }

  @override
  String get premiumJoin => 'Gabung Premium';

  @override
  String get premiumActiveTitle => 'Anda seorang Pendukung';

  @override
  String get premiumActiveMessage =>
      'Terima kasih telah mendukung Digital Minaret. Kontribusi Anda menutupi biaya server dan pengembangan serta menjaga aplikasi tetap gratis untuk semua.';

  @override
  String get supporterBadge => 'Pendukung';

  @override
  String get restorePurchases => 'Pulihkan Pembelian';

  @override
  String get restoreDone => 'Pembelian Anda telah dipulihkan.';

  @override
  String get restoreNone => 'Tidak ditemukan pembelian sebelumnya.';

  @override
  String get manageSubscription => 'Kelola Langganan';

  @override
  String get premiumUnavailable =>
      'Premium saat ini tidak tersedia. Silakan coba lagi nanti.';

  @override
  String get premiumLegal =>
      'Diperpanjang setiap tahun. Batalkan kapan saja dari pengaturan akun toko Anda.';

  @override
  String get termsOfUse => 'Ketentuan Penggunaan (EULA)';

  @override
  String get privacyPolicy => 'Kebijakan Privasi';

  @override
  String get rateCardBody =>
      'Digital Minaret bebas iklan dan gratis. Beberapa kata dari Anda di Store membantu orang lain menemukannya.';

  @override
  String get rateCardButton => 'Tulis Ulasan';

  @override
  String get premiumPromptBody =>
      'Digital Minaret sepenuhnya gratis dan akan selalu begitu — Premium tidak membuka fitur baru apa pun. Jika Anda ingin membantu menutupi biaya server, pemeliharaan, dan pengembangan aplikasi bermanfaat seperti ini, menjadi pendukung Premium adalah cara kecil dan opsional untuk membantu. Tidak ada paksaan sama sekali — terima kasih telah menggunakan aplikasi ini.';

  @override
  String get premiumPromptCta => 'Lihat Premium';

  @override
  String get paPrayerTimesAlarm => 'Alarm waktu salat';

  @override
  String get paPrayerTimesAlarmSubtitle =>
      'Opsional: alarm biasa pada salat yang kamu pilih, tanpa perlu berjalan.';

  @override
  String get paPrayerAlarmLead => 'Bunyikan';

  @override
  String get paPrayerAlarmOnTime => 'Tepat waktu';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return '$minutes mnt sebelum';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return 'Waktunya $prayer';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayer dalam $minutes mnt';
  }

  @override
  String get paAlarmKitDenied =>
      'Tersimpan. Agar berbunyi dalam mode senyap, izinkan Alarm untuk Digital Minaret di Pengaturan.';

  @override
  String get paEdit => 'Ubah';

  @override
  String get paAutoSave => 'Perubahan disimpan otomatis';

  @override
  String get paNoPrayersPicked => 'Belum ada salat dipilih';

  @override
  String get paRingDhikrToStop => 'Berzikir untuk mematikan';

  @override
  String get paDhikrTapHint => 'Ketuk layar setiap kali mengucapkannya';

  @override
  String paDhikrPace(int count) {
    return 'Jangan terburu-buru · maks. $count tiap 10 detik';
  }

  @override
  String get paDhikrTooFast =>
      'Terlalu cepat, hitungan diulang dari nol. Ucapkan zikir setiap ketukan.';

  @override
  String get paDhikrDoneTitle => 'Semoga Allah menerimanya';

  @override
  String get paDhikrDoneBody => 'Alarm sudah mati. Selamat menunaikan salat.';

  @override
  String get paDhikrQurbTitle => 'Penghitung ini dari Qurb';

  @override
  String get paDhikrQurbBody => 'Coba Qurb untuk zikir dan target harianmu.';

  @override
  String get paDhikrQurbButton => 'Unduh';

  @override
  String get paDhikrClose => 'Tutup';

  @override
  String get paMissionTitle => 'Bagaimana cara mematikannya?';

  @override
  String get paMissionNone => 'Biasa';

  @override
  String get paMissionNoneSub => 'Ketuk untuk mematikan, tunda aktif';

  @override
  String get paMissionWalk => 'Berjalan';

  @override
  String get paMissionDhikr => 'Zikir';

  @override
  String get paMissionDhikrSub => 'Hitung zikir acak setiap kali (33–129)';

  @override
  String get paMissionSink => 'Wastafel';

  @override
  String get paMissionSinkSub => 'Foto wastafelmu dengan air mengalir';

  @override
  String get paMissionSoon => 'Segera';

  @override
  String get paDhikrMeaning1 =>
      'Mahasuci Allah dan segala puji bagi-Nya; Mahasuci Allah Yang Mahaagung.';

  @override
  String get paDhikrMeaning2 =>
      'Tidak ada tuhan selain Engkau, Mahasuci Engkau; sungguh aku termasuk orang yang zalim. (Al-Anbiya 87)';

  @override
  String get paDhikrMeaning3 => 'Tidak ada tuhan selain Allah.';

  @override
  String get paDhikrMeaning4 =>
      'Ya Allah, limpahkan salawat kepada junjungan kami Muhammad.';

  @override
  String get paDhikrMeaning5 => 'Aku memohon ampun kepada Allah.';

  @override
  String get paDhikrMeaning6 => 'Mahasuci Allah dari segala kekurangan.';

  @override
  String get paDhikrMeaning7 => 'Segala puji bagi Allah.';

  @override
  String get paDhikrMeaning8 => 'Allah Mahabesar.';

  @override
  String get paDhikrMeaning9 => 'Wahai Allah Yang Mahalembut.';

  @override
  String get paDhikrMeaning10 => 'Salat lebih baik daripada tidur.';

  @override
  String get paSuggestCardTitle => 'Punya cara bangun untuk salat?';

  @override
  String get paSuggestCardBody =>
      'Usulkan; ide terbaik bisa menjadi cara baru mematikan alarm.';

  @override
  String get paSuggestTitle => 'Usulkan cara';

  @override
  String get paSuggestIntro =>
      'Apa yang membantumu bangun untuk salat? Bagikan kepada kami. Ide yang berhasil bagi banyak orang bisa menjadi cara baru mematikan alarm.';

  @override
  String get paSuggestKindLabel => 'Cara jenis apa?';

  @override
  String get paSuggestKindTask => 'Tugas';

  @override
  String get paSuggestKindSound => 'Suara';

  @override
  String get paSuggestKindHabit => 'Kebiasaan';

  @override
  String get paSuggestKindOther => 'Lainnya';

  @override
  String get paSuggestMethodLabel => 'Caramu dalam satu kalimat';

  @override
  String get paSuggestMethodHint => 'mis. Berwudu sebelum mematikan alarm';

  @override
  String get paSuggestDetailsLabel => 'Bagaimana cara kerjanya? (opsional)';

  @override
  String get paSuggestNameLabel => 'Namamu (opsional)';

  @override
  String get paSuggestSend => 'Buka email untuk mengirim';

  @override
  String get paSuggestNote =>
      'Aplikasi email terbuka dengan semua sudah terisi; cukup ketuk Kirim.';

  @override
  String get paRingSinkToStop => 'Pergi ke wastafel untuk mematikannya';

  @override
  String get paSinkSetupTitle => 'Wastafelmu';

  @override
  String get paSinkSetupIntro =>
      'Ambil 3 foto wastafel tempatmu berwudu. Saat alarm berbunyi, kamu akan memotretnya lagi dan menyalakan air.';

  @override
  String get paSinkShot1 => 'Lampu menyala, dari depan';

  @override
  String get paSinkShot2 => 'Satu langkah ke samping';

  @override
  String get paSinkShot3 => 'Cahaya redup, seperti malam';

  @override
  String get paSinkTapToShoot => 'Ketuk untuk memotret';

  @override
  String get paSinkPrivacy =>
      'Pastikan keran dan baskom terlihat. Foto tidak pernah keluar dari ponselmu.';

  @override
  String get paSinkSave => 'Simpan';

  @override
  String get paSinkChange => 'Foto wastafel · Ubah';

  @override
  String get paSinkTryTitle => 'Coba sebelum alarm';

  @override
  String get paSinkTryPhoto => 'Coba foto';

  @override
  String get paSinkTryWater => 'Coba suara air';

  @override
  String get paSinkTryMatch => 'Itu wastafelmu';

  @override
  String get paSinkTryNoMatch => 'Itu tidak mirip wastafelmu';

  @override
  String paSinkScore(String score, String limit) {
    return 'Selisih $score · batas $limit';
  }

  @override
  String paSinkWaterLevel(int percent) {
    return 'Suara air: $percent%';
  }

  @override
  String get paSinkCameraDenied =>
      'Akses kamera mati. Nyalakan di Pengaturan › Digital Minaret.';

  @override
  String get paSinkMicDenied =>
      'Akses mikrofon mati, jadi air tidak terdengar. Nyalakan di Pengaturan › Digital Minaret.';

  @override
  String get paSinkNotSetUp =>
      'Foto wastafel belum ada, jadi alarm ini berhenti dengan ketukan.';

  @override
  String paSinkStep(int n) {
    return 'Langkah $n dari 2';
  }

  @override
  String get paSinkGoTitle => 'Pergi ke wastafel dan nyalakan air';

  @override
  String get paSinkGoBody =>
      'Lalu potret wastafel dari sudut foto yang tersimpan.';

  @override
  String get paSinkOpenCamera => 'Buka kamera';

  @override
  String get paSinkChecking => 'Memeriksa…';

  @override
  String get paSinkNoMatch =>
      'Ini tidak mirip wastafelmu. Coba lagi dari sudut foto yang tersimpan.';

  @override
  String get paSinkSkipPhoto => 'Foto tidak berhasil? Lanjut ke langkah air';

  @override
  String get paSinkRecognized => 'Wastafel dikenali';

  @override
  String get paSinkListening => 'Mendengarkan air mengalir…';

  @override
  String get paSinkListeningBody =>
      'Dekatkan ponsel ke keran. Alarm diam selama mendengarkan.';

  @override
  String get paSinkNoWater =>
      'Aku tidak mendengar air. Buka keran sedikit lagi.';

  @override
  String get paSinkListenAgain => 'Dengarkan lagi';

  @override
  String get paSinkDoneTitle => 'Air mengalir';

  @override
  String get paSinkDoneBody => 'Alarm mati. Berwudulah; salat menantimu.';

  @override
  String get homeLayout => 'Layar utama';

  @override
  String get homeLayoutPickerTitle => 'Pilih layar utama Anda';

  @override
  String get homeLayoutNextFocus => 'Salat berikutnya dulu';

  @override
  String get homeLayoutNextFocusDesc =>
      'Salat berikutnya besar; waktu saat ini kecil di atasnya.';

  @override
  String get homeLayoutCurrentFocus => 'Waktu saat ini dulu';

  @override
  String get homeLayoutCurrentFocusDesc =>
      'Waktu saat ini besar; salat berikutnya kecil di bawahnya.';

  @override
  String get homeLayoutClassic => 'Klasik';

  @override
  String get homeLayoutClassicDesc =>
      'Tampilan asli: waktu saat ini besar, berikutnya dalam satu baris.';

  @override
  String get homeLayoutAllTimes => 'Semua waktu sekaligus';

  @override
  String get homeLayoutAllTimesDesc =>
      'Semua waktu salat dalam satu layar, tanpa menggulir.';

  @override
  String get homeLayoutSelected => 'Dipilih';

  @override
  String get homeLayoutUse => 'Gunakan tata letak ini';

  @override
  String get homeLayoutSwipeHint => 'Geser untuk tata letak lain';

  @override
  String get homeLayoutDay => 'Siang';

  @override
  String get homeLayoutNight => 'Malam';

  @override
  String get settingOn => 'Aktif';

  @override
  String get settingOff => 'Nonaktif';

  @override
  String get holyDayThreeMonths => 'Awal Tiga Bulan Mulia';

  @override
  String get holyDayRegaib => 'Malam Raghaib';

  @override
  String get holyDayMirac => 'Malam Isra Mi\'raj';

  @override
  String get holyDayBerat => 'Malam Nisfu Sya\'ban';

  @override
  String get holyDayRamadanStart => 'Hari Pertama Ramadan';

  @override
  String get holyDayKadir => 'Lailatul Qadar';

  @override
  String get holyDayEidFitr => 'Idulfitri';

  @override
  String get holyDayEidAdha => 'Iduladha';

  @override
  String get holyDayHijriNewYear => 'Tahun Baru Hijriah';

  @override
  String get holyDayAshura => 'Hari Asyura';

  @override
  String get holyDayMevlid => 'Maulid Nabi';

  @override
  String holyDayNightOf(String date) {
    return '$date, malam';
  }

  @override
  String get holyDayGreetKandil => 'Semoga malammu penuh berkah';

  @override
  String get holyDayGreetKadir => 'Semoga Lailatul Qadar penuh berkah bagimu';

  @override
  String get holyDayGreetRamadan => 'Marhaban ya Ramadan';

  @override
  String get holyDayGreetEid => 'Selamat Hari Raya';

  @override
  String get holyDayGreetNewYear => 'Selamat Tahun Baru Hijriah';

  @override
  String get holyDayGreetAshura => 'Semoga Hari Asyura penuh berkah';

  @override
  String get holyDayGreetThreeMonths => 'Semoga tiga bulan ini penuh berkah';

  @override
  String get holyDayBodyNight =>
      'Luangkan beberapa menit malam ini: beberapa rakaat salat, doa yang tulus, sedikit perenungan.';

  @override
  String get holyDayBodyDay =>
      'Beri hatimu beberapa menit hari ini: beberapa rakaat salat, doa yang tulus, sedikit perenungan.';

  @override
  String get holyDayThreeMonthsBegan =>
      'Tiga bulan mulia dimulai hari ini: Rajab, Sya\'ban, dan Ramadan.';

  @override
  String get holyDayContinue => 'Lanjut';

  @override
  String get holyDaySetNightAlarm => 'Pasang alarm untuk malam ini';

  @override
  String holyDayNotifTonight(String name) {
    return 'Malam ini: $name';
  }

  @override
  String get imsakiyeTitle => 'Imsakiyah';

  @override
  String imsakiyeRamadanYear(int year) {
    return 'Ramadan $year';
  }

  @override
  String imsakiyeDayOf(int day) {
    return 'Hari ke-$day Ramadan';
  }

  @override
  String get imsakiyeUntilImsak => 'Menuju imsak';

  @override
  String get imsakiyeUntilIftar => 'Menuju berbuka';

  @override
  String imsakiyeUntilRamadan(int days) {
    return '$days hari menuju Ramadan';
  }

  @override
  String imsakiyeStarts(String date) {
    return 'Mulai $date';
  }

  @override
  String get imsakiyeImsak => 'Imsak';

  @override
  String get imsakiyeIftar => 'Berbuka';

  @override
  String get imsakiyeColDay => 'Hari';

  @override
  String get imsakiyeAccepted => 'Semoga Allah menerima puasa kita';

  @override
  String get sahurAlarmTitle => 'Alarm sahur';

  @override
  String get sahurAlarmSubtitle =>
      'Berbunyi setiap malam Ramadan, sebelum imsak.';

  @override
  String sahurAlarmNext(String when) {
    return 'Berikutnya: $when';
  }

  @override
  String get sahurLeadTitle => 'Berapa lama sebelum imsak?';

  @override
  String sahurLeadMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get sahurRingHeadline => 'Waktu Sahur';

  @override
  String sahurRingTimeToImsak(String time) {
    return 'Menuju imsak: $time';
  }

  @override
  String get sahurNotifBody => 'Saatnya bangun untuk sahur.';

  @override
  String kadirInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari menuju Lailatul Qadar',
      one: 'Lailatul Qadar besok malam',
    );
    return '$_temp0';
  }

  @override
  String holyDayNotifTomorrow(String name) {
    return 'Besok: $name';
  }

  @override
  String holyDayNotifInDays(String name, int days) {
    return '$days hari lagi: $name';
  }
}
