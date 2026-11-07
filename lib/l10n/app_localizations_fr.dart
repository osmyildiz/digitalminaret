// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Digital Minaret';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Chourouk';

  @override
  String get prayerDhuhr => 'Dohr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerJumuah => 'Joumou\'a';

  @override
  String get prayerIftar => 'Iftar';

  @override
  String get prayerSuhoor => 'Souhour';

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
  String get suhoorEnds => 'FIN DU SOUHOUR';

  @override
  String get iftarTime => 'HEURE DE L\'IFTAR';

  @override
  String get unknown => 'Inconnu';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get welcomeSubtitle =>
      'Définissez votre localisation, la méthode de calcul et le madhab pour obtenir des horaires de prière précis.';

  @override
  String get continueButton => 'Continuer';

  @override
  String get close => 'Fermer';

  @override
  String get ok => 'OK';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get submit => 'Envoyer';

  @override
  String get cancel => 'Annuler';

  @override
  String get download => 'Télécharger';

  @override
  String get retry => 'Réessayer';

  @override
  String get settings => 'Paramètres';

  @override
  String get stepLocation => '1. Localisation';

  @override
  String get useCurrentLocation => 'Utiliser la position actuelle';

  @override
  String get enterLocation => 'Saisir une localisation';

  @override
  String get searchLocation => 'Rechercher une localisation';

  @override
  String get cityOrAddress => 'Ville ou adresse';

  @override
  String get noLocationSelected => 'Aucune localisation sélectionnée';

  @override
  String locationSetTo(String cityName) {
    return 'Localisation définie sur $cityName. Horaires de prière actualisés.';
  }

  @override
  String get locationUpdated =>
      'Localisation mise à jour et horaires de prière actualisés.';

  @override
  String get unableToGetLocation =>
      'Impossible d\'obtenir la localisation. Essayez la recherche manuelle.';

  @override
  String get stepCalculationMethod => '2. Méthode de calcul';

  @override
  String get stepAsrMadhab => '3. Madhab pour Asr';

  @override
  String get stepFullAdhanPack => '4. Pack d\'adhan complet';

  @override
  String get adhanPackNote =>
      'L\'adhan de notification reste fixé à 30 secondes. Cette sélection est utilisée pour l\'adhan complet lorsque vous appuyez sur la notification.';

  @override
  String get methodIsna => 'Amérique du Nord (ISNA)';

  @override
  String get methodMuslimWorldLeague => 'Ligue islamique mondiale';

  @override
  String get methodTurkeyDiyanet => 'Diyanet de Türkiye';

  @override
  String get methodEgyptian => 'Égyptienne';

  @override
  String get methodKarachi => 'Karachi (UISC)';

  @override
  String get methodUmmAlQura => 'Oumm al-Qoura (La Mecque)';

  @override
  String get methodDubai => 'Dubaï (Région du Golfe)';

  @override
  String get methodSingapore => 'Singapour / Asie du Sud-Est';

  @override
  String get methodTehran => 'Téhéran (Iran)';

  @override
  String get methodFranceUoif => 'France (UOIF 12°)';

  @override
  String get madhabNonHanafi => 'Non-Hanafi';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get asrMadhab => 'Madhab pour Asr';

  @override
  String get madhabNonHanafiHint => 'Chaféite, Malikite, Hanbalite';

  @override
  String get asrMadhabNote =>
      'Pour le hanafite, l\'Asr commence plus tard (quand l\'ombre vaut deux fois l\'objet) ; pour les autres écoles, plus tôt (ombre = longueur de l\'objet). La Diyanet et la plupart du monde utilisent Non-hanafite.';

  @override
  String get madhabHanafiConfirmTitle => 'Asr hanafite';

  @override
  String get madhabHanafiConfirmBody =>
      'Dans l\'école hanafite, l\'heure de l\'Asr commence environ une heure plus tard que dans les autres écoles. La plupart des calendriers officiels — dont la Diyanet — utilisent l\'Asr standard (non hanafite) ; avec le hanafite, votre Asr apparaîtra donc plus tard que ces calendriers. Voulez-vous tout de même utiliser l\'Asr hanafite ?';

  @override
  String get madhabHanafiConfirmAccept => 'Utiliser le hanafite';

  @override
  String get highLatitudeRule => 'Règle des hautes latitudes';

  @override
  String get highLatitudeRuleNote =>
      'N\'affecte le Fajr et l\'Isha qu\'en été aux latitudes nordiques (ex. Europe du Nord), où le crépuscule réel peut ne pas se produire. Laissez sur Automatique sauf si votre mosquée locale diffère.';

  @override
  String get hlrAuto => 'Automatique (recommandé)';

  @override
  String get hlrAutoHint => 'Meilleure règle pour votre méthode';

  @override
  String get hlrAngle => 'Basée sur l\'angle';

  @override
  String get hlrAngleHint => 'Proportionnelle à la nuit courte';

  @override
  String get hlrSeventh => 'Un septième de la nuit';

  @override
  String get hlrSeventhHint => '1/7 fixe de la nuit';

  @override
  String get hlrMidnight => 'Milieu de la nuit';

  @override
  String get hlrMidnightHint => 'Milieu entre coucher et lever';

  @override
  String get hlrNearestDay => 'Diyanet';

  @override
  String get hlrNearestDayHint => 'Estimation Diyanet hautes latitudes';

  @override
  String get timeFormat => 'Format de l\'heure';

  @override
  String get tfSystem => 'Automatique (appareil)';

  @override
  String get tfH12 => '12 heures (AM/PM)';

  @override
  String get tfH24 => '24 heures';

  @override
  String get advancedSettings => 'Avancé';

  @override
  String get fineTuneTitle => 'Ajustement fin (min)';

  @override
  String get fineTuneNote =>
      'Décalez chaque prière de quelques minutes pour coller à votre mosquée ou calendrier.';

  @override
  String get scrollForAllTimes => 'Tous les horaires ci-dessous';

  @override
  String get location => 'Localisation';

  @override
  String get calculation => 'Calcul';

  @override
  String get notifications => 'Notifications';

  @override
  String get adhanAudio => 'Audio de l\'adhan';

  @override
  String get supportAndTrust => 'Soutien et confiance';

  @override
  String get permissionNeeded => 'Autorisation requise';

  @override
  String get pleaseAllowNotifications =>
      'Veuillez autoriser les notifications dans les réglages de l\'iPhone.';

  @override
  String get fullAdhanOnNotificationTap =>
      'Adhan complet en appuyant sur la notification';

  @override
  String get playDuaAfterAdhan => 'Lire le doua après l\'adhan';

  @override
  String get lockScreenTimeline =>
      'Chronologie des prières sur l\'écran verrouillé';

  @override
  String get whatsNewTitle => 'Nouveautés';

  @override
  String get whatsNewLockScreenTimelineBody =>
      'Chronologie des prières sur l\'écran verrouillé : visualisez d\'un coup d\'œil vos prières de la journée sur l\'écran verrouillé et Dynamic Island. Vous pouvez la désactiver à tout moment dans Réglages → Chronologie des prières sur l\'écran verrouillé.';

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
  String get whatsNewGotIt => 'Compris';

  @override
  String adhanPackLabel(String packName) {
    return 'Pack d\'adhan : $packName';
  }

  @override
  String get adhanPacks => 'Packs d\'adhan';

  @override
  String get downloadAdhanPack => 'Télécharger le pack d\'adhan';

  @override
  String adhanPackDownloadPrompt(String packName) {
    return '$packName sera téléchargé sur votre appareil. Continuer ?';
  }

  @override
  String get downloadingAdhanPack => 'Téléchargement du pack d\'adhan...';

  @override
  String downloadFailed(String error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String packDownloaded(String packName) {
    return '$packName téléchargé.';
  }

  @override
  String get sendFeedback => 'Envoyer un commentaire';

  @override
  String get sendFeedbackSubtitle => 'Ouvrir un formulaire rapide';

  @override
  String get widgetSetup => 'Configuration du widget';

  @override
  String get widgetSetupSubtitle =>
      'Comment ajouter et actualiser le widget en direct sur l\'écran d\'accueil.';

  @override
  String get privacyNotes => 'Politique de confidentialité';

  @override
  String get privacyNotesSubtitle =>
      'Découvrez comment les données sont traitées sur l\'appareil.';

  @override
  String get qurbTileTitle => 'Qurb : Dhikr et Tasbih';

  @override
  String get qurbTileSubtitle =>
      'Notre autre application pour le dhikr et le tasbih';

  @override
  String get thankYouForUsing => 'Merci d\'utiliser Digital Minaret.';

  @override
  String get appAlwaysFree =>
      'Cette application restera toujours sans publicité et gratuite.';

  @override
  String get rateDigitalMinaret => 'Évaluer Digital Minaret';

  @override
  String get couldNotOpenLink =>
      'Impossible d\'ouvrir le lien sur cet appareil.';

  @override
  String couldNotPlayPreview(String error) {
    return 'Impossible de lire l\'aperçu de l\'adhan : $error';
  }

  @override
  String notificationsCouldNotBeScheduled(String error) {
    return 'Les notifications n\'ont pas pu être entièrement programmées : $error';
  }

  @override
  String couldNotContinue(String error) {
    return 'Impossible de continuer. Veuillez réessayer. ($error)';
  }

  @override
  String get hadithOfTheDay => 'Hadith du jour';

  @override
  String get ramadanDua => 'Doua du Ramadan';

  @override
  String get verseFromQuran => 'Verset du Coran';

  @override
  String get hadithBody =>
      'Le mois de Ramadan est venu à vous, un mois béni qu\'Allah vous a prescrit de jeûner. (Nasa\'i)';

  @override
  String get duaBody =>
      'Ô Allah, je Te demande Ton amour, l\'amour de ceux qui T\'aiment, et les actes qui me rapprochent de Ton amour.';

  @override
  String get verseBody =>
      'Ô vous qui avez cru ! Le jeûne vous a été prescrit comme il a été prescrit à ceux qui vous ont précédés, afin que vous atteigniez la piété. (Al-Baqarah 2:183)';

  @override
  String get purchaseDidNotComplete => 'L\'achat n\'a pas abouti.';

  @override
  String get thankYou => 'Merci';

  @override
  String get feedbackSubject => 'Commentaire pour Digital Minaret';

  @override
  String get mailCouldNotBeOpened =>
      'L\'application Mail n\'a pas pu être ouverte.';

  @override
  String get openMailApp => 'Ouvrir l\'application Mail';

  @override
  String get subject => 'Objet';

  @override
  String get yourFeedback => 'Votre commentaire';

  @override
  String get feedbackHint =>
      'Ceci ouvre votre application de messagerie par défaut avec les champs préremplis.';

  @override
  String get privacyNoAccountRequired => 'Aucun compte requis';

  @override
  String get privacyNoAccountBody =>
      'Vous pouvez utiliser l\'application sans créer de compte ni partager de données personnelles.';

  @override
  String get privacyLocationOnDevice => 'La localisation reste sur l\'appareil';

  @override
  String get privacyLocationBody =>
      'La localisation est utilisée uniquement pour calculer les horaires de prière et est stockée localement sur votre téléphone.';

  @override
  String get privacyNoAds => 'Aucune publicité, aucun traceur';

  @override
  String get privacyNoAdsBody =>
      'L\'application ne contient aucun SDK publicitaire ni aucun suivi analytique par défaut.';

  @override
  String get privacyNotificationsLocal => 'Les notifications sont locales';

  @override
  String get privacyNotificationsBody =>
      'Les notifications de prière sont programmées et déclenchées directement sur l\'appareil.';

  @override
  String get privacyFeedbackOptIn => 'Le commentaire est facultatif';

  @override
  String get privacyFeedbackBody =>
      'Si vous appuyez sur commentaire, votre application de messagerie par défaut s\'ouvre. Rien n\'est envoyé automatiquement.';

  @override
  String get widgetSetupTitle => 'Configuration du widget';

  @override
  String get widgetLiveTitle => 'Widget en direct';

  @override
  String get widgetLiveBody =>
      'Le widget affiche la prière en cours, la prochaine prière et le temps restant. Les données se mettent à jour lorsque l\'application calcule/synchronise les horaires de prière, et la chronologie s\'actualise chaque minute.';

  @override
  String get widgetIosTitle => 'iOS';

  @override
  String get widgetIosBody =>
      'Appui long sur l\'écran d\'accueil > + > Digital Minaret > choisir la taille > Ajouter le widget.\nS\'il n\'apparaît pas après une mise à jour : supprimez le widget, ouvrez l\'application une fois, puis ajoutez-le de nouveau.';

  @override
  String get widgetAndroidTitle => 'Android';

  @override
  String get widgetAndroidBody =>
      'Appui long sur l\'écran d\'accueil > Widgets > Digital Minaret.\nSi les données sont obsolètes : supprimez/réajoutez le widget et ouvrez l\'application une fois pour envoyer les horaires à jour.';

  @override
  String get widgetTypographyTitle => 'Typographie';

  @override
  String get widgetTypographyBody =>
      'La typographie du widget est alignée avec le style de l\'application (Cinzel + Manrope) sur iOS et Android.';

  @override
  String get language => 'Langue';

  @override
  String get hijriMuharram => 'Mouharram';

  @override
  String get hijriSafar => 'Safar';

  @override
  String get hijriRabiAwwal => 'Rabi al-Awwal';

  @override
  String get hijriRabiThani => 'Rabi al-Thani';

  @override
  String get hijriJumadaAwwal => 'Joumada al-Oula';

  @override
  String get hijriJumadaThani => 'Joumada al-Thania';

  @override
  String get hijriRajab => 'Rajab';

  @override
  String get hijriShaaban => 'Chaabane';

  @override
  String get hijriRamadan => 'Ramadan';

  @override
  String get hijriShawwal => 'Chawwal';

  @override
  String get hijriDhuAlQadah => 'Dhou al-Qi\'da';

  @override
  String get hijriDhuAlHijjah => 'Dhou al-Hijja';

  @override
  String hijriDateFormat(String day, String month, String year) {
    return '$day $month $year H';
  }

  @override
  String get eidAlFitr => 'Prière de l\'Aïd al-Fitr';

  @override
  String get eidAlAdha => 'Prière de l\'Aïd al-Adha';

  @override
  String get qibla => 'Qibla';

  @override
  String get towardsTheQibla => 'DIRECTION DE LA QIBLA';

  @override
  String get compassNotAvailable =>
      'Le capteur de boussole n\'est pas disponible sur cet appareil.';

  @override
  String get locationRequiredForQibla =>
      'La localisation est necessaire pour determiner la direction de la Qibla.';

  @override
  String get paTitle => 'Alarme de prière';

  @override
  String get paHowItWorks => 'Comment fonctionne l\'alarme ?';

  @override
  String get paTahajjudAlarm => 'Alarme Tahajjud';

  @override
  String get paSabahAlarm => 'Alarme du matin';

  @override
  String get paPresetLastThird => 'Dernier tiers de la nuit';

  @override
  String get paPresetLastThirdSubtitle => 'Heure de réveil recommandée';

  @override
  String get paPresetLastSixth => 'Dernier sixième de la nuit';

  @override
  String get paPresetLastSixthSubtitle =>
      'Tahajjud court / réveil le plus tardif';

  @override
  String get paBadgeMostVirtuous => 'MOMENT LE PLUS MÉRITOIRE';

  @override
  String get paCustomTime => 'Heure personnalisée';

  @override
  String paRangeBetween(String start, String end) {
    return 'Entre $start et $end';
  }

  @override
  String get paSelect => 'Choisir';

  @override
  String paSabahWindowInfo(String shuruq, String latest) {
    return 'Lever du soleil $shuruq · au plus tard $latest';
  }

  @override
  String paMinutesBeforeSunrise(int minutes) {
    return '$minutes min avant le lever du soleil';
  }

  @override
  String get paSaved => 'Vos réglages d\'alarme sont enregistrés.';

  @override
  String get paSave => 'Enregistrer';

  @override
  String paClampedNotice(String time) {
    return 'Votre heure a été ajustée à la plage autorisée : $time';
  }

  @override
  String get paTooShortTahajjud =>
      'Cette nuit est trop courte pour définir une heure de Tahajjud personnalisée.';

  @override
  String get paTooShortSabah =>
      'L\'intervalle entre le Fajr et le lever du soleil est trop court pour une heure personnalisée.';

  @override
  String get paNeedLocation =>
      'Définissez d\'abord votre position, puis vous pourrez régler une alarme.';

  @override
  String get paGuideTitle => 'Guide de l\'alarme';

  @override
  String get paGuideIntro =>
      'La nuit s\'étend de l\'adhan du soir à l\'adhan de l\'aube et se divise en parties. L\'alarme vous réveille au bon moment.';

  @override
  String get paNightJourney => 'Le parcours de la nuit';

  @override
  String get paMarkerEvening => 'Soir';

  @override
  String get paMarkerFajr => 'Fajr';

  @override
  String get paGuideAlarmTeaser =>
      'Le rappel, la marche à effectuer, l\'alerte d\'urgence et le relais vers le Fajr';

  @override
  String get paAlarmBlock1Heading => 'Arrêter en marchant';

  @override
  String get paAlarmBlock1Body =>
      'Pour arrêter l\'alarme, vous devez vraiment vous lever et faire quelques pas. Une simple secousse ou le déverrouillage de l\'écran ne suffit pas. Ce module confirme seulement que vous vous êtes levé ; il ne détecte pas la prière.';

  @override
  String get paAlarmBlock2Heading => 'Rappel intelligent';

  @override
  String get paAlarmBlock2Body =>
      'À mesure que le temps se réduit, l\'intervalle de rappel diminue ; après trois rappels, l\'alarme ne sonne plus qu\'à une minute d\'intervalle. Dans les 10 dernières minutes, le rappel est totalement désactivé.';

  @override
  String get paAlarmBlock3Heading => 'Alerte d\'urgence';

  @override
  String get paAlarmBlock3Body =>
      'Lorsque les dernières minutes arrivent et que vous êtes encore au lit, l\'alarme passe à son niveau le plus élevé et vous avertit d\'une manière impossible à ignorer.';

  @override
  String get paAlarmBlock4Heading => 'Relais vers le Fajr';

  @override
  String get paAlarmBlock4Body =>
      'Quand le Fajr commence, le cycle du Tahajjud se termine et le contrôle passe à l\'alarme du matin.';

  @override
  String get paRingTahajjudHeadline => 'Heure du Tahajjud';

  @override
  String get paRingSabahHeadline => 'Prière du Fajr';

  @override
  String paRingTimeToFajr(String time) {
    return 'Temps avant le Fajr : $time';
  }

  @override
  String paRingTimeToSunrise(String time) {
    return 'Temps avant le lever du soleil : $time';
  }

  @override
  String get paRingEmergency =>
      'URGENT : le temps s\'épuise et vous êtes encore au lit !';

  @override
  String get paRingWalkToStop => 'Marchez pour arrêter l\'alarme';

  @override
  String paRingStepCount(int current, int total) {
    return '$current / $total pas';
  }

  @override
  String get paRingNotShake =>
      'Une simple secousse ou le déverrouillage de l\'écran ne suffit pas.';

  @override
  String get paRingSnooze => 'Rappel';

  @override
  String get paRingSnoozeShort => 'Rappel (1 min)';

  @override
  String get paRingSnoozeOff => 'Rappel désactivé';

  @override
  String get paRingSnoozeDenied =>
      'Le temps est court — le rappel est désactivé. Levez-vous et marchez.';

  @override
  String get paNotifChannelDesc =>
      'Alarmes du Tahajjud et de la prière du Fajr';

  @override
  String get paNotifTahajjudBody =>
      'Levez-vous — il est temps pour la prière de nuit. Marchez pour arrêter.';

  @override
  String get paNotifSabahBody =>
      'Le lever du soleil approche. Levez-vous pour la prière du Fajr ; marchez pour arrêter.';

  @override
  String get paMissedTahajjud =>
      'Vous avez manqué le Tahajjud — vous êtes debout pour le Fajr.';

  @override
  String get paSettingsSubtitle =>
      'Une alarme qui vous sort du lit pour le Tahajjud et le Fajr';

  @override
  String get paSettingsHowItWorksSubtitle =>
      'La division de la nuit, la marche à effectuer et le relais vers le Fajr';

  @override
  String get paRepeat => 'Répéter';

  @override
  String get paEveryDay => 'Tous les jours';

  @override
  String get paRequireWalk => 'Arrêter en marchant';

  @override
  String get paRequireWalkSubtitle => 'Sortez du lit en marchant quelques pas';

  @override
  String get paRingDismiss => 'Arrêter';

  @override
  String get paDemoTitle => 'Tester l\'alarme';

  @override
  String get paDemoSubtitle =>
      'Programmez une alarme unique pour vérifier qu\'elle fonctionne sur cet appareil';

  @override
  String get paDemoIn10s => 'Dans 10 s';

  @override
  String get paDemoIn1m => 'Dans 1 min';

  @override
  String get paDemoScheduled =>
      'Alarme de test programmée. Verrouillez l\'écran — elle sonnera bientôt.';

  @override
  String get paAlarmSound => 'Son de l\'alarme';

  @override
  String get paGaitUnavailable => 'Pas non détectés — arrêter manuellement';

  @override
  String get premium => 'Premium';

  @override
  String get premiumSubtitle =>
      'Soutenez l\'application — toutes les fonctionnalités restent gratuites pour tous.';

  @override
  String get premiumExplanation =>
      'Digital Minaret est entièrement gratuit : sans publicité ni fonctionnalités verrouillées — et cela ne changera pas. Premium ne débloque rien. Votre abonnement couvre les coûts de serveur, de maintenance et de développement, et vous recevez un badge Soutien en remerciement.';

  @override
  String premiumPerYear(String price) {
    return '$price / an';
  }

  @override
  String get premiumJoin => 'Rejoindre Premium';

  @override
  String get premiumActiveTitle => 'Vous êtes un soutien';

  @override
  String get premiumActiveMessage =>
      'Merci de soutenir Digital Minaret. Votre contribution couvre les coûts de serveur et de développement et garde l\'application gratuite pour tous.';

  @override
  String get supporterBadge => 'Soutien';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get restoreDone => 'Vos achats ont été restaurés.';

  @override
  String get restoreNone => 'Aucun achat précédent trouvé.';

  @override
  String get manageSubscription => 'Gérer l\'abonnement';

  @override
  String get premiumUnavailable =>
      'Premium est indisponible pour le moment. Veuillez réessayer plus tard.';

  @override
  String get premiumLegal =>
      'Renouvellement annuel. Annulable à tout moment dans les réglages de votre compte de la boutique.';

  @override
  String get termsOfUse => 'Conditions d\'utilisation (CLUF)';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get satisfactionTitle => 'Comment trouvez-vous l\'application ?';

  @override
  String get satisfactionMessage =>
      'Nous espérons que Digital Minaret vous accompagne bien dans vos prières. Votre avis compte beaucoup pour nous.';

  @override
  String get satisfactionHappyButton => 'J\'apprécie l\'application';

  @override
  String get satisfactionFeedbackButton => 'J\'ai une suggestion';

  @override
  String get satisfactionThankYouTitle => 'Cela compte beaucoup pour nous';

  @override
  String get satisfactionThankYouMessage =>
      'Un court avis aide d\'autres musulmans à découvrir l\'application. Souhaitez-vous partager quelques mots sur le Store ?';

  @override
  String get satisfactionRateNow => 'Laisser un avis';

  @override
  String get premiumPromptBody =>
      'Digital Minaret est, et restera toujours, entièrement gratuit — Premium ne débloque aucune nouvelle fonctionnalité. Si vous souhaitez contribuer aux coûts de serveur, de maintenance et au développement continu d\'applications utiles comme celle-ci, devenir un soutien Premium est un petit geste optionnel. Aucune pression — merci d\'utiliser l\'application, quel que soit votre choix.';

  @override
  String get premiumPromptCta => 'Découvrir Premium';

  @override
  String get paPrayerTimesAlarm => 'Alarmes des prières';

  @override
  String get paPrayerTimesAlarmSubtitle =>
      'Facultatif : une alarme simple aux prières choisies, sans marcher.';

  @override
  String get paPrayerAlarmLead => 'Sonner';

  @override
  String get paPrayerAlarmOnTime => 'À l\'heure';

  @override
  String paPrayerAlarmMinutesBefore(int minutes) {
    return '$minutes min avant';
  }

  @override
  String paPrayerAlarmNow(String prayer) {
    return 'C\'est l\'heure de $prayer';
  }

  @override
  String paPrayerAlarmSoon(String prayer, int minutes) {
    return '$prayer dans $minutes min';
  }

  @override
  String get paAlarmKitDenied =>
      'Enregistré. Pour sonner en mode silencieux, autorisez les Alarmes pour Digital Minaret dans Réglages.';
}
