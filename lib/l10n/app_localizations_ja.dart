// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Digital Minaret';

  @override
  String get prayerFajr => 'ファジュル';

  @override
  String get prayerSunrise => '日の出';

  @override
  String get prayerDhuhr => 'ドゥフル';

  @override
  String get prayerAsr => 'アスル';

  @override
  String get prayerMaghrib => 'マグリブ';

  @override
  String get prayerIsha => 'イシャー';

  @override
  String get prayerJumuah => 'ジュムア';

  @override
  String get prayerIftar => 'イフタール';

  @override
  String get prayerSuhoor => 'スフール';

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
  String get suhoorEnds => 'スフール終了';

  @override
  String get iftarTime => 'イフタールの時刻';

  @override
  String get upNext => '次の時刻';

  @override
  String get tomorrow => '明日';

  @override
  String get nowLabel => '現在';

  @override
  String timeRemaining(String time) {
    return 'あと $time';
  }

  @override
  String get unknown => '不明';

  @override
  String get welcome => 'ようこそ';

  @override
  String get welcomeSubtitle => '位置情報、計算方法、マズハブを設定して、正確な礼拝時刻を始めましょう。';

  @override
  String get continueButton => '続ける';

  @override
  String get close => '閉じる';

  @override
  String get ok => 'OK';

  @override
  String get notNow => '後で';

  @override
  String get submit => '送信';

  @override
  String get cancel => 'キャンセル';

  @override
  String get download => 'ダウンロード';

  @override
  String get retry => '再試行';

  @override
  String get settings => '設定';

  @override
  String get stepLocation => '1. 位置情報';

  @override
  String get useCurrentLocation => '現在地を使用';

  @override
  String get enterLocation => '場所を入力';

  @override
  String get searchLocation => '場所を検索';

  @override
  String get cityOrAddress => '都市または住所';

  @override
  String get noLocationSelected => '場所が選択されていません';

  @override
  String locationSetTo(String cityName) {
    return '場所を $cityName に設定しました。礼拝時刻を更新しました。';
  }

  @override
  String get locationUpdated => '位置情報を更新し、礼拝時刻を再計算しました。';

  @override
  String get unableToGetLocation => '位置情報を取得できません。手動で検索してください。';

  @override
  String get stepCalculationMethod => '2. 計算方法';

  @override
  String get stepAsrMadhab => '3. アスルのマズハブ';

  @override
  String get stepFullAdhanPack => '4. フルアザーンパック';

  @override
  String get adhanPackNote => '通知アザーンは30秒固定です。この選択は、通知をタップしたときのフルアザーンに使用されます。';

  @override
  String get methodIsna => '北米 (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'ムスリム世界連盟';

  @override
  String get methodTurkeyDiyanet => 'トルコ宗務庁';

  @override
  String get methodEgyptian => 'エジプト';

  @override
  String get methodKarachi => 'カラチ (UISC)';

  @override
  String get methodUmmAlQura => 'ウンム・アル=クラー (マッカ)';

  @override
  String get methodDubai => 'ドバイ (湾岸地域)';

  @override
  String get methodSingapore => 'シンガポール / 東南アジア';

  @override
  String get methodTehran => 'テヘラン (イラン)';

  @override
  String get methodFranceUoif => 'フランス (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'ハナフィー以外';

  @override
  String get madhabHanafi => 'ハナフィー';

  @override
  String get asrMadhab => 'アスルのマズハブ';

  @override
  String get madhabNonHanafiHint => 'シャーフィイー・マーリキー・ハンバリー';

  @override
  String get asrMadhabNote =>
      'ハナフィー派ではアスルが遅く始まり（物の影が2倍になる時）、他派では早く始まります（影＝物の長さ）。ディヤーナトと世界の多くは非ハナフィーを使います。';

  @override
  String get madhabHanafiConfirmTitle => 'ハナフィー派のアスル';

  @override
  String get madhabHanafiConfirmBody =>
      'ハナフィー派ではアスル（午後）の時刻が他の学派より約1時間遅く始まります。ディヤーナトを含む多くの公式時刻表は標準（非ハナフィー）のアスルを使うため、ハナフィーを選ぶとアスルがそれらより遅く表示されます。ハナフィーのアスルを使いますか？';

  @override
  String get madhabHanafiConfirmAccept => 'ハナフィーを使う';

  @override
  String get highLatitudeRule => '高緯度ルール';

  @override
  String get highLatitudeRuleNote =>
      '本当の薄明が起きない高緯度（例：北欧）の夏に、ファジュルとイシャーのみに影響します。地元のモスクと異なる場合以外は「自動」のままにしてください。';

  @override
  String get hlrAuto => '自動（推奨）';

  @override
  String get hlrAutoHint => '方式に最適なルール';

  @override
  String get hlrAngle => '角度ベース';

  @override
  String get hlrAngleHint => '短い夜に比例';

  @override
  String get hlrSeventh => '夜の7分の1';

  @override
  String get hlrSeventhHint => '夜の固定1/7';

  @override
  String get hlrMidnight => '夜半';

  @override
  String get hlrMidnightHint => '日没と日の出の中間';

  @override
  String get hlrNearestDay => 'ディヤーナト';

  @override
  String get hlrNearestDayHint => 'ディヤーナトの高緯度推定';

  @override
  String get timeFormat => '時刻形式';

  @override
  String get tfSystem => '自動（端末）';

  @override
  String get tfH12 => '12時間（AM/PM）';

  @override
  String get tfH24 => '24時間';

  @override
  String get advancedSettings => '詳細設定';

  @override
  String get fineTuneTitle => '微調整（分）';

  @override
  String get fineTuneNote => '各礼拝を数分ずらして地元のモスクや暦に合わせられます。';

  @override
  String get scrollForAllTimes => 'すべての時刻は下に';

  @override
  String get location => '位置情報';

  @override
  String get calculation => '計算';

  @override
  String get notifications => '通知';

  @override
  String get adhanAudio => 'アザーン音声';

  @override
  String get supportAndTrust => 'サポートと信頼';

  @override
  String get permissionNeeded => '許可が必要です';

  @override
  String get pleaseAllowNotifications => 'iPhoneの設定で通知を許可してください。';

  @override
  String get fullAdhanOnNotificationTap => '通知タップでフルアザーン再生';

  @override
  String get playDuaAfterAdhan => 'アザーン後にドゥアーを再生';

  @override
  String get lockScreenTimeline => 'ロック画面の礼拝タイムライン';

  @override
  String get whatsNewTitle => '新着情報';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'ロック画面の礼拝タイムライン：ロック画面と Dynamic Island で一日の礼拝を一目で確認できるようになりました。設定 → ロック画面の礼拝タイムラインからいつでもオフにできます。';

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
  String get whatsNewGotIt => '了解';

  @override
  String adhanPackLabel(String packName) {
    return 'アザーンパック: $packName';
  }

  @override
  String get adhanPacks => 'アザーンパック';

  @override
  String get downloadAdhanPack => 'アザーンパックをダウンロード';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return '$packName をデバイスにダウンロードします。続けますか?';
  }

  @override
  String get downloadingAdhanPack => 'アザーンパックをダウンロード中...';

  @override
  String downloadFailed(String error) {
    return 'ダウンロードに失敗しました: $error';
  }

  @override
  String packDownloaded(String packName) {
    return '$packName をダウンロードしました。';
  }

  @override
  String get sendFeedback => 'フィードバックを送信';

  @override
  String get sendFeedbackSubtitle => '簡単なフォームを開く';

  @override
  String get widgetSetup => 'ウィジェットの設定';

  @override
  String get widgetSetupSubtitle => 'ホーム画面のライブウィジェットを追加・更新する方法。';

  @override
  String get privacyNotes => 'プライバシーに関する注意';

  @override
  String get privacyNotesSubtitle => 'デバイス上でデータがどのように扱われるかを読む。';

  @override
  String get qurbTileTitle => 'Qurb：ズィクルとタスビー';

  @override
  String get qurbTileSubtitle => 'ズィクルとタスビーのための私たちの別のアプリ';

  @override
  String get thankYouForUsing => 'Digital Minaret をご利用いただきありがとうございます。';

  @override
  String get appAlwaysFree => 'このアプリは常に広告なし、無料でご利用いただけます。';

  @override
  String get rateDigitalMinaret => 'Digital Minaret を評価する';

  @override
  String get couldNotOpenLink => 'このデバイスでリンクを開けませんでした。';

  @override
  String couldNotPlayPreview(String error) {
    return 'アザーンプレビューを再生できませんでした: $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return '通知を完全にスケジュールできませんでした: $error';
  }

  @override
  String couldNotContinue(String error) {
    return '続行できませんでした。再試行してください。($error)';
  }

  @override
  String get hadithOfTheDay => '今日のハディース';

  @override
  String get ramadanDua => 'ラマダーンのドゥアー';

  @override
  String get verseFromQuran => 'クルアーンの章句';

  @override
  String get hadithBody =>
      'ラマダーンの月があなた方に訪れた。アッラーがあなた方に断食を義務付けた祝福された月である。(ナサーイー)';

  @override
  String get duaBody => 'アッラーよ、あなたの愛を、あなたを愛する者の愛を、そしてあなたの愛に近づける行いを乞い願います。';

  @override
  String get verseBody =>
      '信仰する者よ、断食はあなた方以前の者に課せられたように、あなた方にも課せられた。それはあなた方が主を畏れるためである。(雌牛章 2:183)';

  @override
  String get purchaseDidNotComplete => '購入が完了しませんでした。';

  @override
  String get thankYou => 'ありがとうございます';

  @override
  String get feedbackSubject => 'Digital Minaret へのフィードバック';

  @override
  String get mailCouldNotBeOpened => 'メールアプリを開けませんでした。';

  @override
  String get openMailApp => 'メールアプリを開く';

  @override
  String get subject => '件名';

  @override
  String get yourFeedback => 'ご意見';

  @override
  String get feedbackHint => '既定のメールアプリが、入力済みフィールドで開きます。';

  @override
  String get privacyNoAccountRequired => 'アカウント不要';

  @override
  String get privacyNoAccountBody => 'アカウント作成や個人プロフィール情報の共有なしにアプリを使用できます。';

  @override
  String get privacyLocationOnDevice => '位置情報はデバイス内のみ';

  @override
  String get privacyLocationBody => '位置情報は礼拝時刻の計算にのみ使用され、お使いの携帯にローカルに保存されます。';

  @override
  String get privacyNoAds => '広告なし、トラッカーなし';

  @override
  String get privacyNoAdsBody => 'このアプリには広告 SDK もデフォルトの分析トラッキングもありません。';

  @override
  String get privacyNotificationsLocal => '通知はローカル';

  @override
  String get privacyNotificationsBody => '礼拝通知はデバイス上で直接スケジュールされ、トリガーされます。';

  @override
  String get privacyFeedbackOptIn => 'フィードバックはオプトイン';

  @override
  String get privacyFeedbackBody =>
      'フィードバックをタップすると、既定のメールアプリが開きます。何も自動的に送信されません。';

  @override
  String get widgetSetupTitle => 'ウィジェットの設定';

  @override
  String get widgetLiveTitle => 'ライブウィジェット';

  @override
  String get widgetLiveBody =>
      'ウィジェットは現在の礼拝、次の礼拝、残り時間を表示します。データはアプリが礼拝時刻を計算/同期するときに更新され、タイムラインは毎分更新されます。';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'ホーム画面を長押し > + > Digital Minaret > サイズを選択 > ウィジェットを追加。\n更新後に表示されない場合: ウィジェットを削除し、アプリを一度開いてから再追加してください。';

  @override
  String get widgetAndroidTitle => 'Android';

  @override
  String get widgetAndroidBody =>
      'ホーム画面を長押し > ウィジェット > Digital Minaret。\n古い場合: ウィジェットを削除/再追加し、最新の時刻をプッシュするためにアプリを一度開いてください。';

  @override
  String get widgetTypographyTitle => 'タイポグラフィ';

  @override
  String get widgetTypographyBody =>
      'ウィジェットのタイポグラフィは iOS と Android の両方でアプリのスタイル (Cinzel + Manrope) に揃えています。';

  @override
  String get language => '言語';

  @override
  String get hijriMuharram => 'ムハッラム';

  @override
  String get hijriSafar => 'サファル';

  @override
  String get hijriRabiAwwal => 'ラビーウ・アル=アウワル';

  @override
  String get hijriRabiThani => 'ラビーウ・アッ=サーニー';

  @override
  String get hijriJumadaAwwal => 'ジュマーダー・アル=アウワル';

  @override
  String get hijriJumadaThani => 'ジュマーダー・アッ=サーニー';

  @override
  String get hijriRajab => 'ラジャブ';

  @override
  String get hijriShaaban => 'シャアバーン';

  @override
  String get hijriRamadan => 'ラマダーン';

  @override
  String get hijriShawwal => 'シャウワール';

  @override
  String get hijriDhuAlQadah => 'ズー・アル=カアダ';

  @override
  String get hijriDhuAlHijjah => 'ズー・アル=ヒッジャ';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return 'ヒジュラ暦 $year 年 $month $day 日';
  }

  @override
  String get eidAlFitr => 'イード・アル=フィトル礼拝';

  @override
  String get eidAlAdha => 'イード・アル=アドハー礼拝';

  @override
  String get qibla => 'キブラ';

  @override
  String get towardsTheQibla => 'キブラの方向';

  @override
  String get compassNotAvailable => 'このデバイスではコンパスセンサーを利用できません。';

  @override
  String get locationRequiredForQibla => 'キブラの方向を判定するには位置情報が必要です。';

  @override
  String get paTitle => '礼拝アラーム';

  @override
  String get paHowItWorks => 'アラームの仕組みは？';

  @override
  String get paTahajjudAlarm => 'タハッジュド（夜の礼拝）アラーム';

  @override
  String get paSabahAlarm => '朝のアラーム';

  @override
  String get paPresetLastThird => '夜の最後の3分の1';

  @override
  String get paPresetLastThirdSubtitle => 'おすすめの起床時刻';

  @override
  String get paPresetLastSixth => '夜の最後の6分の1';

  @override
  String get paPresetLastSixthSubtitle => '短いタハッジュド／最も遅い起床';

  @override
  String get paBadgeMostVirtuous => '最も尊い時間';

  @override
  String get paCustomTime => '時刻を指定';

  @override
  String paRangeBetween(String start, String end) {
    return '$start〜$endの間';
  }

  @override
  String get paSelect => '選択';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return '日の出 $shuruq · 最終 $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return '日の出の$minutes分前';
  }

  @override
  String paMinutesBeforeFajr(int minutes) {
    return 'ファジュルの$minutes分前';
  }

  @override
  String paTahajjudFajrInfo(String fajr) {
    return 'ファジュル $fajr';
  }

  @override
  String get paSaved => 'アラーム設定を保存しました。';

  @override
  String get paSave => '保存';

  @override
  String paClampedNotice(String time) {
    return '時刻を許可範囲内に調整しました：$time';
  }

  @override
  String get paTooShortTahajjud => 'この夜は短すぎるため、タハッジュドの時刻を指定できません。';

  @override
  String get paTooShortSabah => 'ファジュルと日の出の間隔が短すぎるため、時刻を指定できません。';

  @override
  String get paNeedLocation => 'まず位置情報を設定すると、アラームを設定できます。';

  @override
  String get paGuideTitle => 'アラームガイド';

  @override
  String get paGuideIntro =>
      '夜は夕方のアザーンから夜明けのアザーンまで続き、いくつかの部分に分かれます。アラームは正しい時間帯にあなたを起こします。';

  @override
  String get paNightJourney => '夜の歩み';

  @override
  String get paMarkerEvening => '夕方';

  @override
  String get paMarkerFajr => 'ファジュル';

  @override
  String get paGuideAlarmTeaser => 'スヌーズ、歩く課題、緊急アラート、ファジュルへの引き継ぎ';

  @override
  String get paAlarmBlock1Heading => '歩いて停止';

  @override
  String get paAlarmBlock1Body =>
      'アラームを止めるには、実際に起き上がって数歩あるく必要があります。一度振るだけや画面のロック解除では止まりません。このモジュールは起きたことを確認するだけで、礼拝そのものは検知しません。';

  @override
  String get paAlarmBlock2Heading => 'スマートスヌーズ';

  @override
  String get paAlarmBlock2Body =>
      '残り時間が少なくなるとスヌーズの間隔が短くなり、3回スヌーズすると1分間隔でのみ鳴ります。最後の10分間はスヌーズが完全に無効になります。';

  @override
  String get paAlarmBlock3Heading => '緊急アラート';

  @override
  String get paAlarmBlock3Body =>
      '残りわずかになってもまだ寝ている場合、アラームは最高レベルまで強まり、見逃せない形で警告します。';

  @override
  String get paAlarmBlock4Heading => 'ファジュルへの引き継ぎ';

  @override
  String get paAlarmBlock4Body => 'ファジュルが始まるとタハッジュドの時間が終わり、朝のアラームに切り替わります。';

  @override
  String get paRingTahajjudHeadline => 'タハッジュドの時間';

  @override
  String get paRingSabahHeadline => 'ファジュルの礼拝';

  @override
  String paRingTimeToFajr(String time) {
    return 'ファジュルまで：$time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return '日の出まで：$time';
  }

  @override
  String get paRingEmergency => '緊急：時間がなくなっています。まだ寝ています！';

  @override
  String get paRingWalkToStop => '歩いてアラームを止める';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total 歩';
  }

  @override
  String get paRingNotShake => '一度振るだけや画面のロック解除では止まりません。';

  @override
  String get paRingSnooze => 'スヌーズ';

  @override
  String get paRingSnoozeShort => 'スヌーズ（1分）';

  @override
  String get paRingSnoozeOff => 'スヌーズ オフ';

  @override
  String get paRingSnoozeDenied => '時間がありません — スヌーズはオフです。起き上がって歩いてください。';

  @override
  String get paNotifChannelDesc => 'タハッジュドとファジュルの礼拝アラーム';

  @override
  String get paNotifTahajjudBody => '起きましょう — 夜の礼拝の時間があります。歩いて止めてください。';

  @override
  String get paNotifSabahBody => '日の出が近づいています。ファジュルの礼拝のために起きましょう。歩いて止めてください。';

  @override
  String get paMissedTahajjud => 'タハッジュドを逃しました — ファジュルに間に合っています。';

  @override
  String get paSettingsSubtitle => 'タハッジュドとファジュルのためにベッドから起こすアラーム';

  @override
  String get paSettingsHowItWorksSubtitle => '夜の区分、歩く課題、ファジュルへの引き継ぎ';

  @override
  String get paRepeat => '繰り返し';

  @override
  String get paEveryDay => '毎日';

  @override
  String get paRequireWalk => '歩いて停止';

  @override
  String get paRequireWalkSubtitle => '数歩歩いてベッドから起きましょう';

  @override
  String get paRingDismiss => '停止';

  @override
  String get paDemoTitle => 'アラームをテスト';

  @override
  String get paDemoSubtitle => 'この端末で動作するか確認するため、一回限りのアラームを設定します';

  @override
  String get paDemoIn10s => '10秒後';

  @override
  String get paDemoIn1m => '1分後';

  @override
  String get paDemoScheduled => 'テストアラームを設定しました。画面をロックしてください。まもなく鳴ります。';

  @override
  String get paAlarmSound => 'アラーム音';

  @override
  String get paSoundClassic => 'クラシック';

  @override
  String get paSoundChime => 'チャイム';

  @override
  String get paSoundPulse => 'パルス';

  @override
  String get paSoundMarimba => 'マリンバ';

  @override
  String get paSoundDigital => 'デジタル';

  @override
  String get paSoundKalimba => 'カリンバ';

  @override
  String get paSoundHarp => 'ハープ';

  @override
  String get paSoundBirdsong => '鳥のさえずり';

  @override
  String get paSoundGentle => 'やさしい目覚め';

  @override
  String get paSoundRipple => 'さざなみ';

  @override
  String get paSoundLoud => '大音量';

  @override
  String get paGaitUnavailable => '歩数を検出できません — 手動で停止';

  @override
  String get premium => 'プレミアム';

  @override
  String get premiumSubtitle => 'アプリを応援 — すべての機能はこれからも無料のままです。';

  @override
  String get premiumExplanation =>
      'Digital Minaret は完全に無料です。広告もロックされた機能もなく、今後も変わりません。プレミアムで解放される機能はありません。購読料はサーバー・保守・開発の費用に充てられ、感謝のしるしとしてサポーターバッジが付与されます。';

  @override
  String premiumPerYear(String price) {
    return '$price / 年';
  }

  @override
  String get premiumJoin => 'プレミアムに参加';

  @override
  String get premiumActiveTitle => 'あなたはサポーターです';

  @override
  String get premiumActiveMessage =>
      'Digital Minaret への応援ありがとうございます。あなたの支援がサーバーと開発の費用を支え、アプリを誰でも無料で使えるようにしています。';

  @override
  String get supporterBadge => 'サポーター';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get restoreDone => '購入が復元されました。';

  @override
  String get restoreNone => '以前の購入が見つかりませんでした。';

  @override
  String get manageSubscription => 'サブスクリプションを管理';

  @override
  String get premiumUnavailable => 'プレミアムは現在ご利用いただけません。後でもう一度お試しください。';

  @override
  String get premiumLegal => '毎年自動更新されます。ストアのアカウント設定からいつでもキャンセルできます。';

  @override
  String get termsOfUse => '利用規約（EULA）';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get rateCardBody =>
      'Digital Minaret は広告なし・無料です。ストアでの一言が、ほかの方がこのアプリを見つける助けになります。';

  @override
  String get rateCardButton => 'レビューを書く';

  @override
  String get premiumPromptBody =>
      'Digital Minaret は完全に無料であり、これからもそうであり続けます — プレミアムは新しい機能を解放するものではありません。サーバー・保守・そしてこのような役立つアプリの開発を支えたいと思われた場合、プレミアムサポーターになることは小さな任意の支援方法です。強制は一切ありません — アプリをご利用いただき、ありがとうございます。';

  @override
  String get premiumPromptCta => 'プレミアムを見る';

  @override
  String get paPrayerTimesAlarm => '礼拝時刻アラーム';

  @override
  String get paPrayerTimesAlarmSubtitle => '任意：選んだ礼拝の時刻に通常のアラーム。歩く必要はありません。';

  @override
  String get paPrayerAlarmLead => '鳴らす時刻';

  @override
  String get paPrayerAlarmOnTime => '時刻ちょうど';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return '$minutes分前';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return '$prayerの時刻です';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayerまであと$minutes分';
  }

  @override
  String get paAlarmKitDenied =>
      '保存しました。消音モードでも鳴らすには、設定でDigital Minaretのアラームを許可してください。';

  @override
  String get paEdit => '編集';

  @override
  String get paAutoSave => '変更は自動で保存されます';

  @override
  String get paNoPrayersPicked => '礼拝が選ばれていません';

  @override
  String get paRingDhikrToStop => 'ズィクルで停止';

  @override
  String get paDhikrTapHint => '唱えるたびに画面をタップ';

  @override
  String paDhikrPace(int count) {
    return '急がずに · 10秒に最大$count回';
  }

  @override
  String get paDhikrTooFast => '速すぎます。カウントをリセットしました。タップごとにズィクルを唱えてください。';

  @override
  String get paDhikrDoneTitle => 'アッラーが受け入れてくださいますように';

  @override
  String get paDhikrDoneBody => 'アラームを止めました。良い礼拝を。';

  @override
  String get paDhikrQurbTitle => 'このカウンターはQurbから';

  @override
  String get paDhikrQurbBody => '毎日のズィクルと目標にはQurbをお試しください。';

  @override
  String get paDhikrQurbButton => '入手';

  @override
  String get paDhikrClose => '閉じる';

  @override
  String get paMissionTitle => '止め方';

  @override
  String get paMissionNone => '通常';

  @override
  String get paMissionNoneSub => 'タップで停止・スヌーズあり';

  @override
  String get paMissionWalk => '歩く';

  @override
  String get paMissionDhikr => 'ズィクル';

  @override
  String get paMissionDhikrSub => '毎回ランダムなズィクルを数える（33〜129回）';

  @override
  String get paMissionSink => '洗面台';

  @override
  String get paMissionSinkSub => '水を出した洗面台の写真で停止';

  @override
  String get paMissionSoon => '近日公開';

  @override
  String get paDhikrMeaning1 => 'アッラーに讃美と称賛あれ。偉大なるアッラーに讃美あれ。';

  @override
  String get paDhikrMeaning2 => 'あなたのほかに神はなく、あなたに讃美あれ。まことに私は不義の者でした。（預言者章87節）';

  @override
  String get paDhikrMeaning3 => 'アッラーのほかに神はなし。';

  @override
  String get paDhikrMeaning4 => 'アッラーよ、我らの主ムハンマドに祝福を。';

  @override
  String get paDhikrMeaning5 => 'アッラーに赦しを請います。';

  @override
  String get paDhikrMeaning6 => 'アッラーはあらゆる欠点から清らかなり。';

  @override
  String get paDhikrMeaning7 => 'アッラーに称賛あれ。';

  @override
  String get paDhikrMeaning8 => 'アッラーは偉大なり。';

  @override
  String get paDhikrMeaning9 => 'おお、慈しみ深きアッラーよ。';

  @override
  String get paDhikrMeaning10 => '礼拝は睡眠に勝る。';

  @override
  String get paSuggestCardTitle => '礼拝のために起きる方法はありますか？';

  @override
  String get paSuggestCardBody => 'ぜひ提案してください。良いアイデアはアラームを止める新しい方法になるかもしれません。';

  @override
  String get paSuggestTitle => '方法を提案';

  @override
  String get paSuggestIntro =>
      '礼拝のために起きるのに何が役立っていますか？ぜひ教えてください。多くの人に役立つアイデアは、アラームを止める新しい方法になるかもしれません。';

  @override
  String get paSuggestKindLabel => 'どんな種類の方法？';

  @override
  String get paSuggestKindTask => 'タスク';

  @override
  String get paSuggestKindSound => '音';

  @override
  String get paSuggestKindHabit => '習慣';

  @override
  String get paSuggestKindOther => 'その他';

  @override
  String get paSuggestMethodLabel => 'あなたの方法（一文で）';

  @override
  String get paSuggestMethodHint => '例：アラームを止める前にウドゥ（清め）をする';

  @override
  String get paSuggestDetailsLabel => 'どのように機能しますか？（任意）';

  @override
  String get paSuggestNameLabel => 'お名前（任意）';

  @override
  String get paSuggestSend => 'メールを開いて送信';

  @override
  String get paSuggestNote => 'すべて入力済みでメールアプリが開きます。送信をタップするだけです。';

  @override
  String get paRingSinkToStop => '止めるには洗面台へ';

  @override
  String get paSinkSetupTitle => 'あなたの洗面台';

  @override
  String get paSinkSetupIntro =>
      'ウドゥ（清め）をする洗面台の写真を3枚撮ってください。アラームが鳴ったら、もう一度撮影して水を流します。';

  @override
  String get paSinkShot1 => '明かりをつけて正面から';

  @override
  String get paSinkShot2 => '一歩横から';

  @override
  String get paSinkShot3 => '夜のような薄暗い明かりで';

  @override
  String get paSinkTapToShoot => 'タップして撮影';

  @override
  String get paSinkPrivacy => '蛇口と洗面ボウルが写るようにしてください。写真がスマートフォンの外に出ることはありません。';

  @override
  String get paSinkSave => '保存';

  @override
  String get paSinkChange => '洗面台の写真 · 変更';

  @override
  String get paSinkTryTitle => 'アラームの前に試す';

  @override
  String get paSinkTryPhoto => '写真を試す';

  @override
  String get paSinkTryWater => '水の音を試す';

  @override
  String get paSinkTryMatch => 'あなたの洗面台です';

  @override
  String get paSinkTryNoMatch => 'あなたの洗面台ではないようです';

  @override
  String paSinkScore(String score, String limit) {
    return '差 $score · 上限 $limit';
  }

  @override
  String paSinkWaterLevel(int percent) {
    return '水の音: $percent%';
  }

  @override
  String get paSinkCameraDenied =>
      'カメラへのアクセスがオフです。設定 › Digital Minaret でオンにしてください。';

  @override
  String get paSinkMicDenied =>
      'マイクへのアクセスがオフのため水の音を聞き取れません。設定 › Digital Minaret でオンにしてください。';

  @override
  String get paSinkNotSetUp => '洗面台の写真がないため、このアラームはタップで止まります。';

  @override
  String paSinkStep(int n) {
    return 'ステップ $n/2';
  }

  @override
  String get paSinkGoTitle => '洗面台へ行き、水を出してください';

  @override
  String get paSinkGoBody => '保存した写真と同じ角度で洗面台を撮影してください。';

  @override
  String get paSinkOpenCamera => 'カメラを開く';

  @override
  String get paSinkChecking => '確認中…';

  @override
  String get paSinkNoMatch => 'あなたの洗面台ではないようです。保存した写真の角度でもう一度試してください。';

  @override
  String get paSinkSkipPhoto => '写真がうまくいかない？水のステップへ';

  @override
  String get paSinkRecognized => '洗面台を確認しました';

  @override
  String get paSinkListening => '流れる水の音を聞いています…';

  @override
  String get paSinkListeningBody => 'スマートフォンを蛇口に近づけてください。聞いている間アラームは止まります。';

  @override
  String get paSinkNoWater => '水の音が聞こえませんでした。蛇口をもう少し開けてください。';

  @override
  String get paSinkListenAgain => 'もう一度聞く';

  @override
  String get paSinkDoneTitle => '水が流れています';

  @override
  String get paSinkDoneBody => 'アラームを止めました。ウドゥをして、礼拝へ。';

  @override
  String get homeLayout => 'ホーム画面';

  @override
  String get homeLayoutPickerTitle => 'ホーム画面を選択';

  @override
  String get homeLayoutNextFocus => '次の礼拝を優先';

  @override
  String get homeLayoutNextFocusDesc => '次の礼拝を大きく、現在の時間帯を上に小さく表示します。';

  @override
  String get homeLayoutCurrentFocus => '現在の時間帯を優先';

  @override
  String get homeLayoutCurrentFocusDesc => '現在の時間帯を大きく、次の礼拝を下に小さく表示します。';

  @override
  String get homeLayoutClassic => 'クラシック';

  @override
  String get homeLayoutClassicDesc => '元のデザイン：現在の時間帯を大きく、次の礼拝を1行で表示。';

  @override
  String get homeLayoutAllTimes => '全時刻を一画面に';

  @override
  String get homeLayoutAllTimesDesc => 'すべての礼拝時刻を1画面に表示。スクロール不要。';

  @override
  String get homeLayoutSelected => '選択中';

  @override
  String get homeLayoutUse => 'このレイアウトを使う';

  @override
  String get homeLayoutSwipeHint => 'スワイプして他のレイアウトを見る';

  @override
  String get homeLayoutDay => '昼';

  @override
  String get homeLayoutNight => '夜';

  @override
  String get settingOn => 'オン';

  @override
  String get settingOff => 'オフ';

  @override
  String get holyDayThreeMonths => '聖なる三か月の始まり';

  @override
  String get holyDayRegaib => 'ラガーイブの夜';

  @override
  String get holyDayMirac => 'ミウラージュの夜';

  @override
  String get holyDayBerat => 'バラーアの夜';

  @override
  String get holyDayRamadanStart => 'ラマダン初日';

  @override
  String get holyDayKadir => 'カドルの夜';

  @override
  String get holyDayEidFitr => 'イード・アル＝フィトル';

  @override
  String get holyDayEidAdha => 'イード・アル＝アドハー';

  @override
  String get holyDayHijriNewYear => 'イスラム新年';

  @override
  String get holyDayAshura => 'アーシューラーの日';

  @override
  String get holyDayMevlid => '預言者生誕祭';

  @override
  String holyDayNightOf(String date) {
    return '$dateの夜';
  }

  @override
  String get holyDayGreetKandil => '祝福された夜を';

  @override
  String get holyDayGreetKadir => '祝福されたカドルの夜を';

  @override
  String get holyDayGreetRamadan => 'ラマダン・ムバーラク';

  @override
  String get holyDayGreetEid => 'イード・ムバーラク';

  @override
  String get holyDayGreetNewYear => '祝福された新しいヒジュラ年を';

  @override
  String get holyDayGreetAshura => '祝福されたアーシューラーの日を';

  @override
  String get holyDayGreetThreeMonths => '祝福された三か月を';

  @override
  String get holyDayBodyNight => '今夜は少しだけ自分のための時間を：短い礼拝、心からのドゥアー、少しの省察。';

  @override
  String get holyDayBodyDay => '今日は心に少しだけ時間を：短い礼拝、心からのドゥアー、少しの省察。';

  @override
  String get holyDayThreeMonthsBegan => '今日から聖なる三か月が始まりました：ラジャブ、シャアバーン、ラマダン。';

  @override
  String get holyDayContinue => '続ける';

  @override
  String get holyDaySetNightAlarm => '今夜のアラームを設定';

  @override
  String holyDayNotifTonight(String name) {
    return '今夜：$name';
  }

  @override
  String get imsakiyeTitle => '断食時刻表';

  @override
  String imsakiyeRamadanYear(int year) {
    return 'ラマダン $year';
  }

  @override
  String imsakiyeDayOf(int day) {
    return 'ラマダン$day日目';
  }

  @override
  String get imsakiyeUntilImsak => 'イムサークまで';

  @override
  String get imsakiyeUntilIftar => 'イフタールまで';

  @override
  String imsakiyeUntilRamadan(int days) {
    return 'ラマダンまであと$days日';
  }

  @override
  String imsakiyeStarts(String date) {
    return '$date開始';
  }

  @override
  String get imsakiyeImsak => 'イムサーク';

  @override
  String get imsakiyeIftar => 'イフタール';

  @override
  String get imsakiyeColDay => '日';

  @override
  String get imsakiyeAccepted => '断食が受け入れられますように';

  @override
  String get sahurAlarmTitle => 'スフール目覚まし';

  @override
  String get sahurAlarmSubtitle => 'ラマダン中の毎晩、イムサーク前に鳴ります。';

  @override
  String sahurAlarmNext(String when) {
    return '次回: $when';
  }

  @override
  String get sahurLeadTitle => 'イムサークの何分前？';

  @override
  String sahurLeadMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get sahurRingHeadline => 'スフールの時間';

  @override
  String sahurRingTimeToImsak(String time) {
    return 'イムサークまで: $time';
  }

  @override
  String get sahurNotifBody => 'スフールのために起きる時間です。';

  @override
  String kadirInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'カドルの夜まであと$days日',
      one: 'カドルの夜は明晩',
    );
    return '$_temp0';
  }

  @override
  String holyDayNotifTomorrow(String name) {
    return '明日は$name';
  }

  @override
  String holyDayNotifInDays(String name, int days) {
    return '$days日後は$name';
  }
}
