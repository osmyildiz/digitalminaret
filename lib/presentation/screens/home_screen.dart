import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/enums/prayer_type.dart';
import '../../core/labels/prayer_label_resolver.dart';
import '../../core/review/review_prompt_policy.dart';
import '../../core/rules/season_rules_service.dart';
import '../../core/time/date_time_provider.dart';
import '../../data/models/prayer_times_model.dart';
import '../../data/services/adhan_service.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/storage_service.dart';
import '../../features/holy_days/domain/holy_days.dart';
import '../../features/holy_days/presentation/holy_day_screen.dart';
import '../../features/ramadan/domain/ramadan_calendar.dart';
import '../../features/ramadan/presentation/imsakiye_screen.dart';
import '../../features/prayer_alarm/application/alarm_times_resolver.dart';
import '../../features/prayer_alarm/data/alarm_kit_service.dart';
import '../../features/prayer_alarm/data/alarm_repository.dart';
import '../../features/prayer_alarm/presentation/alarm_setup_screen.dart';
import '../../data/services/premium_service.dart';
import '../../data/services/review_service.dart';
import '../providers/location_provider.dart';
import '../providers/prayer_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/mini_qibla_compass.dart';
import '../widgets/premium_promo_dialog.dart';
import 'premium_screen.dart';
import '../widgets/whats_new_tour.dart';
import '../../core/enums/time_format.dart';
import '../../core/enums/home_layout.dart';
import '../../core/utils/locale_string.dart';
import '../../core/utils/time_format_x.dart';
import '../../l10n/app_localizations.dart';
import 'qibla_screen.dart';
import 'settings_screen.dart';
import '../../core/dev/store_shot.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.dateTimeProvider = const SystemDateTimeProvider(),
    this.seasonRulesService = const DefaultSeasonRulesService(),
    this.prayerLabelResolver = const PrayerLabelResolver(),
    this.showQiblaCompass = true,
    this.showWhatsNew = false,
  });

  final DateTimeProvider dateTimeProvider;
  final SeasonRulesService seasonRulesService;
  final PrayerLabelResolver prayerLabelResolver;
  final bool showQiblaCompass;
  // Set by SplashScreen for returning users on first launch after an
  // update with a new "what's new" announcement. Triggers a one-time
  // info dialog explaining the new feature; dismissal writes the
  // current version into storage so it does not appear again.
  final bool showWhatsNew;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final AudioService _audioService = AudioService();
  final StorageService _storageService = StorageService();
  late final AnimationController _particleController;
  late final List<_OrnamentConfig> _ramadanOrnaments;
  // Off while the Ramadan icon in the top capsule hangs on its own thread:
  // with the ornaments around it the icon got lost.
  static const bool _showRamadanHangingDecor = false;
  // Prayer-alarm entry: shown on Android (full-screen intent + alarm-usage
  // channel) and where AlarmKit exists (iOS 26+), the one iOS where the
  // alarm reliably rings through Silent mode. Older iOS keeps it hidden.
  bool _showAlarmEntry = false;
  static const bool _debugForcePhase = false;
  static const _ThemePhase _debugForcedPhase = _ThemePhase.night;
  bool _reviewChecked = false;
  // Hint that the full prayer list lives one screen below the full-height hero.
  // The chevron fades out as soon as the user starts scrolling.
  final ScrollController _homeScroll = ScrollController();
  bool _atTop = true;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && Platform.isAndroid) _showAlarmEntry = true;
    AlarmKitService().isSupported.then((supported) {
      if (mounted && supported) setState(() => _showAlarmEntry = true);
    });
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
    _homeScroll.addListener(() {
      final atTop = _homeScroll.offset < 40;
      if (atTop != _atTop && mounted) {
        setState(() => _atTop = atTop);
      }
    });
    _ramadanOrnaments = _buildRandomRamadanOrnaments();
    _refreshPremiumBadge();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // On a holy day (Diyanet calendar) the first open shows the
      // full-screen greeting; that launch then shows no other prompt.
      final holy = await maybeShowHolyDaySplash(
        context,
        canSetAlarm: context.read<LocationProvider>().location != null,
        now: widget.dateTimeProvider.now(),
      );
      if (!mounted) return;
      if (holy.action == HolyDayAction.setNightAlarm) _openPrayerAlarm();
      if (StoreShot.enabled) {
        StoreShot.openRing();
        final Widget? page = switch (StoreShot.screen) {
          'imsakiye' => const ImsakiyeScreen(),
          'qibla' => const QiblaScreen(),
          'language' => const SettingsScreen(section: SettingsSection.language),
          'adhan' => const SettingsScreen(section: SettingsSection.adhan),
          'calculation' =>
            const SettingsScreen(section: SettingsSection.calculation),
          _ => null,
        };
        if (StoreShot.screen == 'alarm') _openPrayerAlarm();
        if (page != null) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => page),
          );
        }
        return;
      }
      if (holy.shown) {
        if (widget.showWhatsNew) _showWhatsNewSheet();
        return;
      }
      // At most one prompt per launch. The store review sheet is the
      // rarest (see ReviewPromptPolicy), so when it is requested the
      // premium promo waits for a later launch.
      final reviewRequested = await _maybeRequestReview();
      if (mounted && !reviewRequested) {
        await maybeShowPremiumPromoDialog(
          context,
          storageService: _storageService,
          premiumService: PremiumService(),
        );
      }
      if (mounted && widget.showWhatsNew) {
        _showWhatsNewSheet();
      }
    });
  }

  Future<void> _refreshPremiumBadge() async {
    final isPremium = await PremiumService().isPremium();
    if (mounted && isPremium != _isPremium) {
      setState(() => _isPremium = isPremium);
    }
  }

  Future<void> _openPremiumScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PremiumScreen()),
    );
    await _refreshPremiumBadge();
  }

  void _openPrayerAlarm() {
    final location = context.read<LocationProvider>().location;
    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.paNeedLocation)),
      );
      return;
    }
    final settings = context.read<SettingsProvider>().settings;
    final resolver = AlarmTimesResolver(
      adhanService: AdhanService(),
      latitude: location.latitude,
      longitude: location.longitude,
      method: settings.calculationMethod,
      madhab: settings.madhab,
      highLatitudeRule: settings.highLatitudeRule,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AlarmSetupScreen(
          nightWindow: resolver.upcomingNight(widget.dateTimeProvider.now()),
          repository: AlarmRepository(),
        ),
      ),
    );
  }

  Future<void> _showWhatsNewSheet() async {
    if (!mounted) return;
    // Persist BEFORE showing so the tour is treated as "seen" the
    // moment we commit to displaying it. Persisting only after
    // dismissal meant users who force-quit the app while the tour was
    // open (a common reflex on a surprise popup) never wrote the
    // version flag, so the tour kept reappearing every launch.
    await _storageService.setLastSeenOnboardingVersion(
      AppConstants.currentOnboardingVersion,
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => const WhatsNewTour(),
    );
  }

  @override
  void dispose() {
    _particleController.dispose();
    _homeScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prayerProvider = context.watch<PrayerProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final timeFormat = context.watch<SettingsProvider>().settings.timeFormat;
    final layout = context.watch<SettingsProvider>().settings.homeLayout;
    final nextFocus = layout == HomeLayout.nextFocus;
    final prayerTimes = prayerProvider.prayerTimes;

    if (prayerTimes == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final now = widget.dateTimeProvider.now();
    final model = _buildTimingModel(prayerTimes, now);
    final phase = _debugForcePhase
        ? _debugForcedPhase
        : _phaseByPrayer(model.activePrayer);
    final isRamadan = widget.seasonRulesService.isRamadan(
      now,
      cityName: locationProvider.location?.cityName,
    );
    final isIftarCountdown =
        isRamadan &&
        model.nextPrayer == PrayerType.maghrib &&
        model.timeUntilNext <= const Duration(hours: 1);
    final iftarWarmth = isIftarCountdown
        ? (1 -
              (model.timeUntilNext.inSeconds /
                      const Duration(hours: 1).inSeconds)
                  .clamp(0.0, 1.0))
        : 0.0;
    final palette = _paletteFor(phase);
    final dynamicConeColor = Color.lerp(
      palette.coneColor,
      const Color(0xFFFFA85C),
      iftarWarmth,
    )!;
    final dynamicAccentColor = Color.lerp(
      palette.accentColor,
      const Color(0xFFFFB066),
      iftarWarmth,
    )!;
    final isDayTime = phase == _ThemePhase.day;
    final primaryTextColor = isDayTime
        ? const Color(0xFF14233D)
        : palette.primaryTextColor;
    final accentColor = isDayTime
        ? const Color(0xFFA66722)
        : dynamicAccentColor;
    final textShadows = isDayTime
        ? <Shadow>[
            Shadow(color: Colors.white.withValues(alpha: 0.26), blurRadius: 12),
          ]
        : <Shadow>[
            Shadow(
              color: const Color(0xFFFFD98F).withValues(alpha: 0.55),
              blurRadius: 34,
            ),
          ];

    final activePrayerName = _displayPrayerName(
      context,
      model.activePrayer,
      now,
      isRamadan,
    );
    final activePrayerArabic = _arabicByPrayer(model.activePrayer, now);
    final activePrayerTime =
        formatClock(context, model.activePrayerTime, timeFormat);
    final nextPrayerTime =
        formatClock(context, model.nextPrayerTime, timeFormat);
    final nextPrayerName = _displayPrayerName(
      context,
      model.nextPrayer,
      model.nextPrayerTime,
      isRamadan,
    );
    final nextPrayerArabic =
        _arabicByPrayer(model.nextPrayer, model.nextPrayerTime);
    final l = AppLocalizations.of(context)!;
    // In Ramadan the suhoor / iftar wording replaces the generic label.
    final upNextBase = isRamadan && model.nextPrayer == PrayerType.fajr
        ? l.suhoorEnds
        : isRamadan && model.nextPrayer == PrayerType.maghrib
        ? l.iftarTime
        : l.upNext;
    final upNextLabel = DateUtils.isSameDay(model.nextPrayerTime, now)
        ? upNextBase
        : '$upNextBase · ${l.tomorrow}';
    // Inverted hero: next prayer big, current prayer small on top.
    final heroArabic = nextFocus ? nextPrayerArabic : activePrayerArabic;
    final heroName = nextFocus ? nextPrayerName : activePrayerName;
    final heroTime = nextFocus ? nextPrayerTime : activePrayerTime;
    final previewBlock = _NextPrayerPreview(
      label: (nextFocus ? l.nowLabel : upNextLabel)
          .toLocaleUpperCase(context),
      arabic: nextFocus ? activePrayerArabic : nextPrayerArabic,
      name: (nextFocus ? activePrayerName : nextPrayerName)
          .toLocaleUpperCase(context),
      time: nextFocus ? activePrayerTime : nextPrayerTime,
      accentColor: accentColor,
      textColor: primaryTextColor,
      isDayTime: isDayTime,
    );
    // Classic layout: the original one-line "NEXT  time" readout.
    final classicNextLabel = isRamadan
        ? (model.nextPrayer == PrayerType.fajr
              ? l.suhoorEnds
              : model.nextPrayer == PrayerType.maghrib
              ? l.iftarTime
              : nextPrayerName.toLocaleUpperCase(context))
        : nextPrayerName.toLocaleUpperCase(context);
    final isJumuahActive =
        now.weekday == DateTime.friday &&
        model.activePrayer == PrayerType.dhuhr;
    final eidLabel = _localizedEidLabel(context, now);
    final eidPrayerTime = formatClock(
      context,
      prayerTimes.sunrise.add(const Duration(minutes: 45)),
      timeFormat,
    );
    final phaseProgress = _phaseProgress(
      start: model.activePrayerTime,
      end: model.nextPrayerTime,
      now: now,
    );

    final size = MediaQuery.of(context).size;

    final Widget topBar = Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // IntrinsicWidth lets the compass centre
                              // under the date/location block's width.
                              IntrinsicWidth(
                                child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    DateFormat('d MMM y',
                                            Localizations.localeOf(context)
                                                .languageCode)
                                        .format(now),
                                    style: GoogleFonts.cinzel(
                                      color: palette.topMetaColor,
                                      fontSize: 13,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        color: palette.topMetaColor.withValues(
                                          alpha: 0.8,
                                        ),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        locationProvider.location?.cityName ??
                                            AppLocalizations.of(context)!.unknown,
                                        style: GoogleFonts.manrope(
                                          color: palette.topMetaColor,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Qibla sits under the location it is
                                  // computed from, not among the actions.
                                  if (widget.showQiblaCompass) ...[
                                    const SizedBox(height: 10),
                                    const Center(child: MiniQiblaCompass()),
                                  ],
                                ],
                              ),
                              ),
                              Row(
                                children: [
                                  ValueListenableBuilder<bool>(
                                    valueListenable: AudioService.isPlaying,
                                    builder: (context, playing, _) {
                                      if (!playing) {
                                        return const SizedBox.shrink();
                                      }
                                      return ValueListenableBuilder<bool>(
                                        valueListenable: AudioService.isMuted,
                                        builder: (context, muted, _) {
                                          return IconButton(
                                            onPressed: _audioService.toggleMute,
                                            icon: Icon(
                                              muted
                                                  ? Icons.volume_off_rounded
                                                  : Icons.volume_up_rounded,
                                              color: accentColor,
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                  // Alarm + settings share one capsule so the
                                  // corner reads as a single tidy control
                                  // group as entries are added.
                                  _TopActionCapsule(
                                    color: palette.topMetaColor,
                                    onLight: isDayTime,
                                    actions: [
                                      // Ramadan / imsakiye, always one tap
                                      // away; pulses through the three
                                      // holy months.
                                      _TopAction(
                                        icon: FlutterIslamicIcons.crescentMoon,
                                        pulse: isThreeMonths(
                                          widget.dateTimeProvider.now(),
                                        ),
                                        tooltip: AppLocalizations.of(
                                          context,
                                        )!.imsakiyeTitle,
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const ImsakiyeScreen(),
                                          ),
                                        ),
                                      ),
                                      if (_showAlarmEntry)
                                        _TopAction(
                                          icon: Icons.alarm_on_rounded,
                                          tooltip: AppLocalizations.of(
                                            context,
                                          )!.paTitle,
                                          onTap: _openPrayerAlarm,
                                        ),
                                      _TopAction(
                                        icon: Icons.tune_rounded,
                                        tooltip: AppLocalizations.of(
                                          context,
                                        )!.settings,
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const SettingsScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          );

    final Widget countdownBlock = Builder(
                            builder: (_) {
                              final remaining = model.timeUntilNext.isNegative
                                  ? Duration.zero
                                  : model.timeUntilNext;
                              final urgent = remaining.inMinutes < 5;
                              final warn =
                                  !urgent && remaining.inMinutes < 15;
                              // Day (gold bg) needs darker, saturated
                              // shades for contrast; night (navy bg)
                              // keeps the brighter ones.
                              final countdownColor = urgent
                                  ? (isDayTime
                                      ? const Color(0xFFA3261B)
                                      : const Color(0xFFE85A5A))
                                  : warn
                                      ? (isDayTime
                                          ? const Color(0xFF9A5410)
                                          : const Color(0xFFFFA552))
                                      : accentColor;
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _durationText(remaining),
                                    style: GoogleFonts.manrope(
                                      color: countdownColor,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                      height: 1,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                      shadows: [
                                        Shadow(
                                          color: countdownColor.withValues(
                                            alpha: 0.35,
                                          ),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: 180,
                                    child: ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(999),
                                      child: Stack(
                                        children: [
                                          Container(
                                            height: 4,
                                            color: Colors.white
                                                .withValues(alpha: 0.12),
                                          ),
                                          FractionallySizedBox(
                                            widthFactor: phaseProgress,
                                            child: Container(
                                              height: 4,
                                              decoration: BoxDecoration(
                                                color: countdownColor,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: countdownColor
                                                        .withValues(
                                                          alpha: 0.55,
                                                        ),
                                                    blurRadius: 5,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );

    return Scaffold(
      backgroundColor: palette.backgroundColors.first,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: palette.backgroundColors,
                  stops: palette.backgroundStops,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ParticlePainter(
                    animationValue: _particleController.value,
                    count: isRamadan
                        ? (palette.particleCount * 1.2).round()
                        : palette.particleCount,
                    color: palette.particleColor,
                    minRadius: palette.particleMinRadius,
                    maxRadius: palette.particleMaxRadius,
                    maxOpacity: isRamadan
                        ? (palette.particleMaxOpacity + 0.06).clamp(0.0, 1.0)
                        : palette.particleMaxOpacity,
                    style: palette.particleStyle,
                  ),
                );
              },
            ),
          ),
          if (iftarWarmth > 0)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(
                          0xFFFF9A4A,
                        ).withValues(alpha: 0.16 * iftarWarmth),
                        Colors.transparent,
                        const Color(
                          0xFFFF7E3F,
                        ).withValues(alpha: 0.12 * iftarWarmth),
                      ],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
            ),
          if (palette.showPattern)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  opacity: palette.patternOpacity,
                  child: CustomPaint(
                    painter: _SacredPatternPainter(color: palette.patternColor),
                  ),
                ),
              ),
            ),
          Positioned(
            top: -120,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: size.height * 0.92,
                child: CustomPaint(
                  painter: _LightConePainter(
                    color: dynamicConeColor,
                    intensity: palette.coneIntensity,
                    isDayTime: isDayTime,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: layout == HomeLayout.allTimes
                ? _buildAllTimesBody(
                    topBar: topBar,
                    countdownBlock: countdownBlock,
                    prayerTimes: prayerTimes,
                    model: model,
                    now: now,
                    palette: palette,
                    isDayTime: isDayTime,
                    isRamadan: isRamadan,
                    timeFormat: timeFormat,
                    accentColor: accentColor,
                    primaryTextColor: primaryTextColor,
                    textShadows: textShadows,
                    arabic: activePrayerArabic,
                    name: activePrayerName,
                  )
                : SingleChildScrollView(
              controller: _homeScroll,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(
                    height: size.height,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          topBar,
                          const Spacer(),
                          if (nextFocus) ...[
                            previewBlock,
                            const SizedBox(height: 30),
                            Text(
                              upNextLabel.toLocaleUpperCase(context),
                              style: GoogleFonts.manrope(
                                color: primaryTextColor.withValues(alpha: 0.75),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _arabicScriptLocale(context)
                                  ? heroName
                                  : heroArabic,
                              style: GoogleFonts.amiri(
                                fontSize: 84,
                                height: 1,
                                color: accentColor,
                                shadows: textShadows,
                              ),
                            ),
                          ),
                          if (!_arabicScriptLocale(context)) ...[
                            const SizedBox(height: 8),
                            Text(
                              heroName.toLocaleUpperCase(context),
                              style: GoogleFonts.cinzel(
                                color: accentColor,
                                letterSpacing: 2.4,
                                fontSize: 44,
                                fontWeight: FontWeight.w600,
                                shadows: textShadows,
                              ),
                            ),
                          ],
                          // Active prayer time — primary hero element.
                          Text(
                            heroTime,
                            style: GoogleFonts.manrope(
                              color: primaryTextColor,
                              fontSize: 46,
                              fontWeight: isDayTime
                                  ? FontWeight.w500
                                  : FontWeight.w300,
                              letterSpacing: 1,
                            ),
                          ),
                          if (isJumuahActive) const SizedBox(height: 4),
                          const SizedBox(height: 6),
                          // Countdown sits just below the hero time as a
                          // secondary readout. Color escalates as deadline
                          // approaches: < 15 min → orange, < 5 min → red.
                          countdownBlock,
                          SizedBox(height: layout == HomeLayout.classic ? 12 : 22),
                          SizedBox(
                            width: 260,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (layout == HomeLayout.classic)
                                  SizedBox(
                                    width: double.infinity,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '$classicNextLabel  $nextPrayerTime',
                                        maxLines: 1,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.cinzel(
                                          color: isDayTime
                                              ? primaryTextColor
                                              : accentColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.1,
                                        ),
                                      ),
                                    ),
                                  ),
                                // Next prayer: a smaller echo of the hero
                                // (same fonts, same hierarchy) so the next
                                // time is readable at a glance.
                                if (layout == HomeLayout.currentFocus)
                                  previewBlock,
                                if (eidLabel != null) ...[
                                  const SizedBox(height: 7),
                                  Text(
                                    '✨ ${eidLabel.toLocaleUpperCase(context)} ✨  $eidPrayerTime',
                                    style: GoogleFonts.cinzel(
                                      color: accentColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          _kadirPill(now, prayerTimes.fajr, accentColor),
                          SizedBox(height: layout == HomeLayout.classic ? 90 : 36),
                          AnimatedBuilder(
                            animation: _particleController,
                            builder: (context, child) {
                              final drift =
                                  math.sin(
                                    _particleController.value * math.pi * 2,
                                  ) *
                                  7;
                              return Transform.translate(
                                offset: Offset(0, drift),
                                child: child,
                              );
                            },
                            child: SizedBox(
                              width: 16,
                              height: 90,
                              child: CustomPaint(
                                painter: _SlimDownArrowPainter(
                                  color: accentColor.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _localizedHijriDate(context, now),
                            style: GoogleFonts.cinzel(
                              color: palette.bottomDateColor,
                              fontSize: 16,
                              letterSpacing: 1.2,
                              shadows: [
                                Shadow(
                                  color: palette.accentColor.withValues(
                                    alpha: 0.24,
                                  ),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            locationProvider.location?.cityName ?? AppLocalizations.of(context)!.unknown,
                            style: GoogleFonts.manrope(
                              color: palette.bottomMetaColor,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 22),
                          AnimatedBuilder(
                            animation: _particleController,
                            builder: (context, child) {
                              final drift =
                                  math.sin(
                                    (_particleController.value * math.pi * 2) +
                                        1.2,
                                  ) *
                                  5;
                              return Transform.translate(
                                offset: Offset(0, drift),
                                child: child,
                              );
                            },
                            child: SizedBox(
                              width: 12,
                              height: 14,
                              child: CustomPaint(
                                painter: _ThinChevronDownPainter(
                                  color: palette.topMetaColor.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    // Bottom padding ensures the last row (Isha) clears
                    // curved screen edges, gesture home-indicator areas,
                    // and tighter device chrome on phones that report
                    // a smaller SafeArea inset than the actual visual
                    // bottom. 40dp is enough breathing room on every
                    // device we tested without leaving a dead gap.
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, palette.listOverlayColor],
                      ),
                    ),
                    child: Column(
                      children: _buildPrayerRows(
                        layout != HomeLayout.classic,
                        prayerTimes,
                        model,
                        now,
                        palette,
                        isDayTime,
                        isRamadan,
                        timeFormat,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isRamadan && _showRamadanHangingDecor)
            Positioned(
              top: 0,
              left: 84,
              right: 84,
              child: _RamadanHangingDecor(
                animationValue: _particleController.value,
                accentColor: accentColor,
                ornaments: _ramadanOrnaments,
              ),
            ),
          PositionedDirectional(
            start: 16,
            bottom: 14,
            child: SafeArea(
              child: GestureDetector(
                onTap: _openPremiumScreen,
                child: PremiumMedallion(
                  isSupporter: _isPremium,
                  isDay: isDayTime,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 350),
                opacity: _atTop && layout != HomeLayout.allTimes ? 1 : 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.scrollForAllTimes,
                      style: TextStyle(
                        color: palette.topMetaColor,
                        fontSize: 11,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: palette.topMetaColor,
                      size: 26,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_OrnamentConfig> _buildRandomRamadanOrnaments() {
    final random = math.Random();
    final iconPool = <IconData>[
      FlutterIslamicIcons.solidLantern,
      FlutterIslamicIcons.solidCrescentMoon,
      FlutterIslamicIcons.solidMinaret,
      FlutterIslamicIcons.solidQibla,
    ];

    IconData randomIcon() => iconPool[random.nextInt(iconPool.length)];

    return <_OrnamentConfig>[
      _OrnamentConfig(
        xFactor: 0.06,
        lineHeight: 96,
        iconSize: 14,
        icon: Icons.star_rounded,
        phaseShift: 0.15,
        motionAmplitude: 3,
        speedFactor: 0.95,
      ),
      _OrnamentConfig(
        xFactor: 0.20,
        lineHeight: (78 + random.nextInt(44)).toDouble(),
        iconSize: (14 + random.nextInt(4)).toDouble(),
        icon: randomIcon(),
        phaseShift: random.nextDouble(),
        motionAmplitude: (5 + random.nextInt(6)).toDouble(),
        speedFactor: 0.92 + random.nextDouble() * 0.16,
        onTap: _showHadithFromOrnament,
        tooltip: 'Hadith of the Day',
      ),
      _OrnamentConfig(
        xFactor: 0.34,
        lineHeight: (78 + random.nextInt(52)).toDouble(),
        iconSize: (14 + random.nextInt(5)).toDouble(),
        icon: randomIcon(),
        phaseShift: random.nextDouble(),
        motionAmplitude: (5 + random.nextInt(7)).toDouble(),
        speedFactor: 0.92 + random.nextDouble() * 0.16,
      ),
      _OrnamentConfig(
        xFactor: 0.50,
        lineHeight: (88 + random.nextInt(56)).toDouble(),
        iconSize: (16 + random.nextInt(5)).toDouble(),
        icon: randomIcon(),
        phaseShift: random.nextDouble(),
        motionAmplitude: (8 + random.nextInt(5)).toDouble(),
        speedFactor: 0.94 + random.nextDouble() * 0.14,
        onTap: _showDuaFromOrnament,
        tooltip: 'Ramadan Dua',
      ),
      _OrnamentConfig(
        xFactor: 0.66,
        lineHeight: (78 + random.nextInt(52)).toDouble(),
        iconSize: (14 + random.nextInt(5)).toDouble(),
        icon: randomIcon(),
        phaseShift: random.nextDouble(),
        motionAmplitude: (5 + random.nextInt(7)).toDouble(),
        speedFactor: 0.92 + random.nextDouble() * 0.16,
      ),
      _OrnamentConfig(
        xFactor: 0.80,
        lineHeight: (78 + random.nextInt(44)).toDouble(),
        iconSize: (14 + random.nextInt(4)).toDouble(),
        icon: randomIcon(),
        phaseShift: random.nextDouble(),
        motionAmplitude: (5 + random.nextInt(6)).toDouble(),
        speedFactor: 0.92 + random.nextDouble() * 0.16,
        onTap: _showVerseFromOrnament,
        tooltip: 'Verse from the Quran',
      ),
      _OrnamentConfig(
        xFactor: 0.94,
        lineHeight: 96,
        iconSize: 14,
        icon: Icons.star_rounded,
        phaseShift: 0.73,
        motionAmplitude: 3,
        speedFactor: 0.95,
      ),
    ];
  }

  void _showHadithFromOrnament() {
    final l = AppLocalizations.of(context)!;
    _showRamadanContentDialog(
      title: l.hadithOfTheDay,
      body: l.hadithBody,
    );
  }

  void _showDuaFromOrnament() {
    final l = AppLocalizations.of(context)!;
    _showRamadanContentDialog(
      title: l.ramadanDua,
      body: l.duaBody,
    );
  }

  void _showVerseFromOrnament() {
    final l = AppLocalizations.of(context)!;
    _showRamadanContentDialog(
      title: l.verseFromQuran,
      body: l.verseBody,
    );
  }

  /// Asks the platform for its review sheet on the non-alarm path (several
  /// separate days of use). Skipped on a launch that announces something
  /// new, and whenever another dialog (e.g. the update alert) is on top.
  Future<bool> _maybeRequestReview() async {
    if (_reviewChecked || !mounted || widget.showWhatsNew) {
      return false;
    }
    _reviewChecked = true;
    // Let the home screen settle first; the review sheet should not be the
    // first thing a launch shows.
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return false;
    }
    return ReviewService(
      storageService: _storageService,
    ).maybeRequest(ReviewTrigger.appOpen);
  }

  Future<void> _showRamadanContentDialog({
    required String title,
    required String body,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              decoration: BoxDecoration(
                color: const Color(0xFF111623).withValues(alpha: 0.68),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFFFD98F).withValues(alpha: 0.45),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD98F).withValues(alpha: 0.14),
                    blurRadius: 26,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.toLocaleUpperCase(dialogContext),
                          style: GoogleFonts.cinzel(
                            color: const Color(0xFFFFE6A8),
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          body,
                          style: GoogleFonts.manrope(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: Text(
                              AppLocalizations.of(context)!.close,
                              style: GoogleFonts.manrope(
                                color: const Color(0xFFFFD98F),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: Curves.easeOutBack.transform(anim1.value),
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  /// Single-screen layout: compact hero + all six times, no scrolling.
  /// The rows sit in a scale-down FittedBox so short phones shrink the
  /// list instead of overflowing.
  Widget _buildAllTimesBody({
    required Widget topBar,
    required Widget countdownBlock,
    required PrayerTimesModel prayerTimes,
    required _TimingModel model,
    required DateTime now,
    required _PhasePalette palette,
    required bool isDayTime,
    required bool isRamadan,
    required TimeFormat timeFormat,
    required Color accentColor,
    required Color primaryTextColor,
    required List<Shadow> textShadows,
    required String arabic,
    required String name,
  }) {
    final l = AppLocalizations.of(context)!;
    final width = MediaQuery.of(context).size.width - 40;
    final entries = <_PrayerEntry>[
      _PrayerEntry(PrayerType.fajr, prayerTimes.fajr),
      _PrayerEntry(PrayerType.sunrise, prayerTimes.sunrise),
      _PrayerEntry(PrayerType.dhuhr, prayerTimes.dhuhr),
      _PrayerEntry(PrayerType.asr, prayerTimes.asr),
      _PrayerEntry(PrayerType.maghrib, prayerTimes.maghrib),
      _PrayerEntry(PrayerType.isha, prayerTimes.isha),
    ];
    final upNextBase = isRamadan && model.nextPrayer == PrayerType.fajr
        ? l.suhoorEnds
        : isRamadan && model.nextPrayer == PrayerType.maghrib
        ? l.iftarTime
        : l.upNext;
    final upNextLabel = DateUtils.isSameDay(model.nextPrayerTime, now)
        ? upNextBase
        : '$upNextBase · ${l.tomorrow}';
    final rowColor = isDayTime
        ? palette.activeCardTextColor
        : palette.inactiveTextColor;

    final rows = entries.map((entry) {
      final isActive = entry.type == model.activePrayer;
      final isNext = entry.type == model.nextPrayer;
      final isPassed = now.isAfter(entry.time) && !isActive && !isNext;
      final when = isNext ? model.nextPrayerTime : now;
      return _CompactPrayerRow(
        name: _displayPrayerName(context, entry.type, when, isRamadan),
        arabic: _arabicByPrayer(entry.type, when),
        time: formatClock(
          context,
          isNext ? model.nextPrayerTime : entry.time,
          timeFormat,
        ),
        icon: _iconByPrayer(entry.type),
        textColor: rowColor,
        accentColor: accentColor,
        palette: palette,
        faded: isPassed,
        fadedOpacity: isDayTime ? 0.6 : 0.5,
        tag: isNext
            ? upNextLabel.toLocaleUpperCase(context)
            : isActive
            ? l.nowLabel.toLocaleUpperCase(context)
            : null,
        highlighted: isNext,
        current: isActive,
      );
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          topBar,
          const Spacer(flex: 2),
          Text(
            l.nowLabel.toLocaleUpperCase(context),
            style: GoogleFonts.manrope(
              color: primaryTextColor.withValues(alpha: 0.7),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _arabicScriptLocale(context) ? name : arabic,
            style: GoogleFonts.amiri(
              fontSize: 52,
              height: 1,
              color: accentColor,
              shadows: textShadows,
            ),
          ),
          if (!_arabicScriptLocale(context))
          Text(
            name.toLocaleUpperCase(context),
            style: GoogleFonts.cinzel(
              color: accentColor,
              letterSpacing: 2,
              fontSize: 30,
              fontWeight: FontWeight.w600,
              shadows: textShadows,
            ),
          ),
          const SizedBox(height: 8),
          countdownBlock,
          _kadirPill(now, prayerTimes.fajr, accentColor),
          const Spacer(),
          Flexible(
            flex: 14,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: width,
                child: Column(mainAxisSize: MainAxisSize.min, children: rows),
              ),
            ),
          ),
          const Spacer(),
          Text(
            _localizedHijriDate(context, now),
            style: GoogleFonts.cinzel(
              color: palette.bottomDateColor,
              fontSize: 14,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 58),
        ],
      ),
    );
  }

  List<Widget> _buildPrayerRows(
    bool highlightNext,
    PrayerTimesModel times,
    _TimingModel model,
    DateTime now,
    _PhasePalette palette,
    bool isDayTime,
    bool isRamadan,
    TimeFormat timeFormat,
  ) {
    final entries = <_PrayerEntry>[
      _PrayerEntry(PrayerType.fajr, times.fajr),
      _PrayerEntry(PrayerType.sunrise, times.sunrise),
      _PrayerEntry(PrayerType.dhuhr, times.dhuhr),
      _PrayerEntry(PrayerType.asr, times.asr),
      _PrayerEntry(PrayerType.maghrib, times.maghrib),
      _PrayerEntry(PrayerType.isha, times.isha),
    ];

    final l = AppLocalizations.of(context)!;
    // The hero above shows the period we are in; the list highlights the
    // prayer that comes next, so the two screens answer different
    // questions ("where am I?" / "what's next?").
    final nextIsTomorrow = !DateUtils.isSameDay(model.nextPrayerTime, now);
    final upNextBase = isRamadan && model.nextPrayer == PrayerType.fajr
        ? l.suhoorEnds
        : isRamadan && model.nextPrayer == PrayerType.maghrib
        ? l.iftarTime
        : l.upNext;
    final upNextLabel =
        nextIsTomorrow ? '$upNextBase · ${l.tomorrow}' : upNextBase;
    return entries.map((entry) {
      final isActive = entry.type == model.activePrayer;
      final isNext = entry.type == model.nextPrayer;
      final isPassed = now.isAfter(entry.time) && !isActive && !isNext;

      // Classic layout keeps the original list: the current period is the
      // highlighted card and the next prayer is a plain row.
      if (!highlightNext) {
        if (isActive) {
          final nextName = _displayPrayerName(
            context,
            model.nextPrayer,
            model.nextPrayerTime,
            isRamadan,
          );
          final nextLabel = isRamadan
              ? (model.nextPrayer == PrayerType.fajr
                    ? l.suhoorEnds
                    : model.nextPrayer == PrayerType.maghrib
                    ? l.iftarTime
                    : nextName.toLocaleUpperCase(context))
              : nextName.toLocaleUpperCase(context);
          return _ActivePrayerCard(
            prayerName: _displayPrayerName(context, entry.type, now, isRamadan),
            prayerArabic: _arabicByPrayer(entry.type, now),
            time: formatClock(context, entry.time, timeFormat),
            nextInfo: '$nextLabel · ${_durationText(model.timeUntilNext)}',
            icon: _iconByPrayer(entry.type),
            palette: palette,
          );
        }
        return _InactivePrayerRow(
          prayerName: _displayPrayerName(context, entry.type, now, isRamadan),
          time: formatClock(context, entry.time, timeFormat),
          icon: _iconByPrayer(entry.type),
          faded: now.isAfter(entry.time),
          textColor: isDayTime
              ? palette.activeCardTextColor
              : palette.inactiveTextColor,
          fadedOpacity: isDayTime ? 1.0 : 0.55,
        );
      }

      if (isNext) {
        return _ActivePrayerCard(
          label: upNextLabel.toLocaleUpperCase(context),
          prayerName: _displayPrayerName(
            context,
            entry.type,
            model.nextPrayerTime,
            isRamadan,
          ),
          prayerArabic: _arabicByPrayer(entry.type, model.nextPrayerTime),
          time: formatClock(context, model.nextPrayerTime, timeFormat),
          nextInfo: l.timeRemaining(_durationText(model.timeUntilNext)),
          icon: _iconByPrayer(entry.type),
          palette: palette,
        );
      }

      final rowName = _displayPrayerName(context, entry.type, now, isRamadan);
      return _InactivePrayerRow(
        prayerName: isActive ? '$rowName · ${l.nowLabel}' : rowName,
        time: formatClock(context, entry.time, timeFormat),
        icon: _iconByPrayer(entry.type),
        faded: isPassed,
        textColor: isDayTime
            ? palette.activeCardTextColor
            : palette.inactiveTextColor,
        fadedOpacity: isDayTime ? 1.0 : 0.55,
      );
    }).toList();
  }

  _TimingModel _buildTimingModel(PrayerTimesModel times, DateTime now) {
    final ordered = <MapEntry<PrayerType, DateTime>>[
      MapEntry(PrayerType.fajr, times.fajr),
      MapEntry(PrayerType.sunrise, times.sunrise),
      MapEntry(PrayerType.dhuhr, times.dhuhr),
      MapEntry(PrayerType.asr, times.asr),
      MapEntry(PrayerType.maghrib, times.maghrib),
      MapEntry(PrayerType.isha, times.isha),
    ];

    PrayerType active = PrayerType.isha;
    PrayerType nextPrayer = PrayerType.fajr;
    DateTime activeTime = ordered.last.value;
    DateTime nextTime = ordered.first.value;

    if (now.isBefore(ordered.first.value)) {
      active = PrayerType.isha;
      activeTime = ordered.last.value.subtract(const Duration(days: 1));
      nextPrayer = ordered.first.key;
      nextTime = ordered.first.value;
    } else {
      for (int i = 0; i < ordered.length; i++) {
        final current = ordered[i];
        final nextEntry = i + 1 < ordered.length
            ? ordered[i + 1]
            : MapEntry(
                ordered.first.key,
                ordered.first.value.add(const Duration(days: 1)),
              );

        if ((now.isAtSameMomentAs(current.value) ||
                now.isAfter(current.value)) &&
            now.isBefore(nextEntry.value)) {
          active = current.key;
          activeTime = current.value;
          nextPrayer = nextEntry.key;
          nextTime = nextEntry.value;
          break;
        }
      }

      if (now.isAfter(ordered.last.value)) {
        active = ordered.last.key;
        activeTime = ordered.last.value;
        nextPrayer = ordered.first.key;
        nextTime = ordered.first.value.add(const Duration(days: 1));
      }
    }

    return _TimingModel(
      activePrayer: active,
      activePrayerTime: activeTime,
      nextPrayer: nextPrayer,
      nextPrayerTime: nextTime,
      timeUntilNext: nextTime.difference(now).isNegative
          ? Duration.zero
          : nextTime.difference(now),
    );
  }

  _ThemePhase _phaseByPrayer(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return _ThemePhase.dawnFajr;
      case PrayerType.sunrise:
      case PrayerType.dhuhr:
      case PrayerType.asr:
        return _ThemePhase.day;
      case PrayerType.maghrib:
      case PrayerType.isha:
        return _ThemePhase.night;
    }
  }

  _PhasePalette _paletteFor(_ThemePhase phase) {
    switch (phase) {
      case _ThemePhase.night:
        return const _PhasePalette(
          backgroundColors: <Color>[
            Color(0xFF02030A),
            Color(0xFF071330),
            Color(0xFF02030A),
          ],
          accentColor: Color(0xFFFFD98F),
          primaryTextColor: Color(0xFFEFF3FF),
          topMetaColor: Color(0xFFCFD7F0),
          chipBackground: Color(0x1AFFFFFF),
          chipBorder: Color(0x2AFFFFFF),
          bottomDateColor: Color(0xDCE6D4A3),
          bottomMetaColor: Color(0x66FFFFFF),
          listOverlayColor: Color(0xCC03040A),
          activeCardColor: Color(0xA0111623),
          activeCardTextColor: Color(0xFFEFF3FF),
          inactiveTextColor: Color(0xB3D2DAF3),
          passedInactiveTextColor: Color(0x66C7D0EA),
          coneColor: Color(0xFFFFE6A8),
          coneIntensity: 1.0,
          particleColor: Color(0xFFFFFFFF),
          particleCount: 72,
          particleMinRadius: 0.4,
          particleMaxRadius: 1.9,
          particleMaxOpacity: 0.58,
          particleStyle: _ParticleStyle.starfield,
        );
      case _ThemePhase.dawnFajr:
        return const _PhasePalette(
          backgroundColors: <Color>[
            Color(0xFF0D1332),
            Color(0xFF30204E),
            Color(0xFF6C4456),
          ],
          accentColor: Color(0xFFFFD98F),
          primaryTextColor: Color(0xFFEFF3FF),
          topMetaColor: Color(0xFFCFD7F0),
          chipBackground: Color(0x20FFFFFF),
          chipBorder: Color(0x2DFFFFFF),
          bottomDateColor: Color(0xDCE6D4A3),
          bottomMetaColor: Color(0x66FFFFFF),
          listOverlayColor: Color(0xBB140B17),
          activeCardColor: Color(0xA31F1D2A),
          activeCardTextColor: Color(0xFFEFF3FF),
          inactiveTextColor: Color(0xB3D2DAF3),
          passedInactiveTextColor: Color(0x66C7D0EA),
          coneColor: Color(0xFFFFCF8A),
          coneIntensity: 1.0,
          particleColor: Color(0xFFFFE8C4),
          particleCount: 66,
          particleMinRadius: 0.5,
          particleMaxRadius: 2.0,
          particleMaxOpacity: 0.54,
          particleStyle: _ParticleStyle.starfield,
        );
      case _ThemePhase.dawnMaghrib:
        return const _PhasePalette(
          backgroundColors: <Color>[
            Color(0xFF2B1028),
            Color(0xFF3D1E4A),
            Color(0xFF13213F),
          ],
          accentColor: Color(0xFFFFC88B),
          primaryTextColor: Color(0xFFF8EEE7),
          topMetaColor: Color(0xFFEAD8C8),
          chipBackground: Color(0x20FFFFFF),
          chipBorder: Color(0x2DFFFFFF),
          bottomDateColor: Color(0xE6F4D09C),
          bottomMetaColor: Color(0x99FFFFFF),
          listOverlayColor: Color(0xBB140B19),
          activeCardColor: Color(0xA3271D30),
          activeCardTextColor: Color(0xFFF8EFE8),
          inactiveTextColor: Color(0xD9F0DCCB),
          passedInactiveTextColor: Color(0x88E1CEBF),
          coneColor: Color(0xFFFFBD72),
          coneIntensity: 0.95,
          particleColor: Color(0xFFFFE3BE),
          particleCount: 58,
          particleMinRadius: 0.45,
          particleMaxRadius: 1.8,
          particleMaxOpacity: 0.5,
          particleStyle: _ParticleStyle.starfield,
        );
      case _ThemePhase.day:
        return const _PhasePalette(
          backgroundColors: <Color>[
            Color(0xFFB9883D),
            Color(0xFFD1A75F),
            Color(0xFFE5BF7A),
          ],
          backgroundStops: <double>[0.0, 0.58, 1.0],
          accentColor: Color(0xFFA66722),
          primaryTextColor: Color(0xFF14233D),
          topMetaColor: Color(0xFF5A3C1D),
          chipBackground: Color(0x52F1DDAC),
          chipBorder: Color(0xA9D9AB50),
          bottomDateColor: Color(0xCC5A3F20),
          bottomMetaColor: Color(0xAA5D4225),
          listOverlayColor: Color(0x885A3F20),
          activeCardColor: Color(0xBEEAD2A2),
          activeCardTextColor: Color(0xFF14233D),
          inactiveTextColor: Color(0xCC4E371B),
          passedInactiveTextColor: Color(0x91553C20),
          coneColor: Color(0xFFFFF8E8),
          coneIntensity: 1.08,
          particleColor: Color(0xFFFFE6A0),
          particleCount: 68,
          particleMinRadius: 0.45,
          particleMaxRadius: 1.7,
          particleMaxOpacity: 0.24,
          particleStyle: _ParticleStyle.dust,
          showPattern: true,
          patternOpacity: 0.52,
          patternColor: Color(0x66F7E18D),
          titleShadowOpacity: 0.1,
        );
    }
  }

  String _durationText(Duration d) {
    final safe = d.isNegative ? Duration.zero : d;
    final h = safe.inHours;
    final m = safe.inMinutes.remainder(60);
    final s = safe.inSeconds.remainder(60);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double _phaseProgress({
    required DateTime start,
    required DateTime end,
    required DateTime now,
  }) {
    final totalSeconds = end.difference(start).inSeconds;
    if (totalSeconds <= 0) {
      return 1;
    }
    final elapsed = now.difference(start).inSeconds;
    final ratio = elapsed / totalSeconds;
    return ratio.clamp(0.0, 1.0);
  }

  String _localizedPrayerName(BuildContext context, PrayerType type) {
    final l = AppLocalizations.of(context)!;
    switch (type) {
      case PrayerType.fajr: return l.prayerFajr;
      case PrayerType.sunrise: return l.prayerSunrise;
      case PrayerType.dhuhr: return l.prayerDhuhr;
      case PrayerType.asr: return l.prayerAsr;
      case PrayerType.maghrib: return l.prayerMaghrib;
      case PrayerType.isha: return l.prayerIsha;
    }
  }

  String _displayPrayerName(BuildContext context, PrayerType type, DateTime now, bool isRamadan) {
    final l = AppLocalizations.of(context)!;
    if (type == PrayerType.dhuhr && now.weekday == DateTime.friday) return l.prayerJumuah;
    if (type == PrayerType.maghrib && isRamadan) return l.prayerIftar;
    if (type == PrayerType.fajr && isRamadan) return l.prayerSuhoor;
    return _localizedPrayerName(context, type);
  }

  String _arabicByPrayer(PrayerType type, DateTime now) {
    switch (type) {
      case PrayerType.fajr:
        return 'فجر';
      case PrayerType.sunrise:
        return 'شروق';
      case PrayerType.dhuhr:
        return now.weekday == DateTime.friday ? 'جمعة' : 'ظهر';
      case PrayerType.asr:
        return 'عصر';
      case PrayerType.maghrib:
        return 'مغرب';
      case PrayerType.isha:
        return 'عشاء';
    }
  }

  /// Laylat al-Qadr reminder above the Hijri date during Ramadan's last ten
  /// nights: a countdown that opens the imsakiye, and on the night itself
  /// the holy-day greeting (with its "set a night alarm" button).
  Widget _kadirPill(DateTime now, DateTime fajrToday, Color accent) {
    // Dev-only: --dart-define=FORCE_KADIR_NOW=2027-03-02T20:00 previews
    // the pill on a simulator.
    const forced = String.fromEnvironment('FORCE_KADIR_NOW');
    final r = kadirReminder(
      forced.isEmpty ? now : DateTime.parse(forced),
      fajrToday: fajrToday,
    );
    if (r == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final tonight = r.daysLeft == 0;
    final text = tonight
        ? l.holyDayNotifTonight(l.holyDayKadir)
        : l.kadirInDays(r.daysLeft);
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          if (!tonight) {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ImsakiyeScreen()),
            );
            return;
          }
          final action = await Navigator.of(context).push<HolyDayAction>(
            PageRouteBuilder<HolyDayAction>(
              transitionDuration: const Duration(milliseconds: 450),
              pageBuilder: (_, __, ___) => HolyDayScreen(
                day: r.day.date,
                canSetAlarm:
                    context.read<LocationProvider>().location != null,
              ),
              transitionsBuilder: (_, anim, __, child) =>
                  FadeTransition(opacity: anim, child: child),
            ),
          );
          if (action == HolyDayAction.setNightAlarm && mounted) {
            _openPrayerAlarm();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: accent.withValues(alpha: tonight ? 0.16 : 0.08),
            border: Border.all(
              color: accent.withValues(alpha: tonight ? 0.6 : 0.3),
            ),
            boxShadow: tonight
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.25),
                      blurRadius: 16,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 14, color: accent),
              const SizedBox(width: 7),
              Text(
                text,
                style: GoogleFonts.manrope(
                  color: accent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: accent.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _localizedHijriDate(BuildContext context, DateTime date) {
    final l = AppLocalizations.of(context)!;
    final h = widget.seasonRulesService.toHijri(date);
    final monthNames = [
      l.hijriMuharram, l.hijriSafar, l.hijriRabiAwwal, l.hijriRabiThani,
      l.hijriJumadaAwwal, l.hijriJumadaThani, l.hijriRajab, l.hijriShaaban,
      l.hijriRamadan, l.hijriShawwal, l.hijriDhuAlQadah, l.hijriDhuAlHijjah,
    ];
    final monthName = monthNames[h.month - 1];
    return l.hijriDateFormat(h.day.toString(), monthName, h.year.toString());
  }

  String? _localizedEidLabel(BuildContext context, DateTime date) {
    final l = AppLocalizations.of(context)!;
    final h = widget.seasonRulesService.toHijri(date);
    if (h.month == 10 && h.day == 1) return l.eidAlFitr;
    if (h.month == 12 && h.day == 10) return l.eidAlAdha;
    return null;
  }

  IconData _iconByPrayer(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return Icons.wb_twilight_rounded;
      case PrayerType.sunrise:
        return Icons.wb_sunny_outlined;
      case PrayerType.dhuhr:
        return Icons.sunny;
      case PrayerType.asr:
        return Icons.light_mode_outlined;
      case PrayerType.maghrib:
        return Icons.brightness_3_outlined;
      case PrayerType.isha:
        return Icons.nightlight_round;
    }
  }
}

/// Arabic, Persian and Urdu already write prayer names in Arabic script, so
/// the calligraphic line *is* the name: those locales show one line (the
/// localized, context-aware name in Amiri) instead of calligraphy + a Latin
/// display-font line that would just repeat it.
bool _arabicScriptLocale(BuildContext context) => const {'ar', 'fa', 'ur'}
    .contains(Localizations.localeOf(context).languageCode);

class _CompactPrayerRow extends StatelessWidget {
  const _CompactPrayerRow({
    required this.name,
    required this.arabic,
    required this.time,
    required this.icon,
    required this.textColor,
    required this.accentColor,
    required this.palette,
    required this.faded,
    required this.fadedOpacity,
    required this.tag,
    required this.highlighted,
    required this.current,
  });

  final String name;
  final String arabic;
  final String time;
  final IconData icon;
  final Color textColor;
  final Color accentColor;
  final _PhasePalette palette;
  final bool faded;
  final double fadedOpacity;
  final String? tag;
  final bool highlighted;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final base = highlighted
        ? palette.activeCardTextColor
        : faded
        ? textColor.withValues(alpha: fadedOpacity)
        : textColor;
    final nameColor = highlighted || current ? accentColor : base;
    final row = Row(
      children: [
        Icon(icon, color: highlighted ? accentColor : base, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (tag != null)
                Text(
                  tag!,
                  style: GoogleFonts.manrope(
                    color: base.withValues(alpha: 0.75),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
              Text(
                name.toLocaleUpperCase(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cinzel(
                  color: nameColor,
                  fontSize: highlighted ? 22 : 19,
                  fontWeight: highlighted || current
                      ? FontWeight.w700
                      : FontWeight.w500,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),
        if (!_arabicScriptLocale(context))
        Text(
          arabic,
          style: GoogleFonts.amiri(
            color: (highlighted ? accentColor : base).withValues(alpha: 0.8),
            fontSize: highlighted ? 22 : 18,
            height: 1,
          ),
        ),
        const SizedBox(width: 14),
        Text(
          time,
          style: GoogleFonts.manrope(
            color: base,
            fontSize: highlighted ? 28 : 24,
            fontWeight: highlighted ? FontWeight.w500 : FontWeight.w300,
          ),
        ),
      ],
    );
    if (!highlighted) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        child: row,
      );
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
      decoration: BoxDecoration(
        color: palette.activeCardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.74),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.18),
            blurRadius: 18,
          ),
        ],
      ),
      child: row,
    );
  }
}

class _TopAction {
  const _TopAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.pulse = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  /// Gently glows on and off to draw the eye.
  final bool pulse;
}

/// Rounded glass capsule that groups the top-right actions.
class _TopActionCapsule extends StatelessWidget {
  const _TopActionCapsule({
    required this.color,
    required this.actions,
    this.onLight = false,
  });

  final Color color;

  /// Daytime's amber sky: the pulsing icon switches to navy on a light halo,
  /// since gold on gold disappears.
  final bool onLight;
  final List<_TopAction> actions;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < actions.length; i++) {
      if (i > 0) {
        children.add(
          Container(
            width: 1,
            height: 18,
            color: color.withValues(alpha: 0.25),
          ),
        );
      }
      final a = actions[i];
      children.add(
        Tooltip(
          message: a.tooltip,
          child: InkResponse(
            onTap: a.onTap,
            radius: 22,
            child: SizedBox(
              width: 42,
              height: 40,
              child: a.pulse
                  ? _PulsingIcon(icon: a.icon, color: color, onLight: onLight)
                  : Icon(a.icon, color: color, size: 21),
            ),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// The Ramadan capsule icon. It breathes between the capsule colour and a
/// warm gold glow, and every so often lets itself down on a thin gold
/// thread like a hanging ornament, sways a little, and climbs back into
/// place. Respects the system's reduce-motion setting.
class _PulsingIcon extends StatefulWidget {
  const _PulsingIcon({
    required this.icon,
    required this.color,
    this.onLight = false,
  });

  final IconData icon;
  final Color color;
  final bool onLight;

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with TickerProviderStateMixin {
  static const _gold = Color(0xFFFFD98F);
  static const _navy = Color(0xFF14233D);
  static const _cream = Color(0xFFFFF6E2);
  static const double _dropDepth = 52;

  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  Timer? _next;

  @override
  void initState() {
    super.initState();
    _schedule(const Duration(milliseconds: 2500));
  }

  void _schedule(Duration wait) {
    _next?.cancel();
    _next = Timer(wait, () async {
      if (!mounted) return;
      if (!MediaQuery.of(context).disableAnimations) {
        await _drop.forward(from: 0);
      }
      if (mounted) _schedule(const Duration(seconds: 14));
    });
  }

  @override
  void dispose() {
    _next?.cancel();
    _breath.dispose();
    _drop.dispose();
    super.dispose();
  }

  /// How far down the icon hangs, 0..1: falls with a small spring, hangs,
  /// then is wound back up.
  static double _depth(double t) {
    if (t < 0.28) return Curves.easeOutBack.transform(t / 0.28);
    if (t < 0.76) return 1;
    return 1 - Curves.easeInOutCubic.transform((t - 0.76) / 0.24);
  }

  /// Swing angle (radians) around the thread's anchor, settling while it
  /// hangs.
  static double _swing(double t) {
    if (t < 0.18 || t > 0.86) return 0;
    final u = (t - 0.18) / 0.68;
    return 0.16 * math.sin(u * math.pi * 3.2) * math.pow(1 - u, 1.4);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_breath, _drop]),
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_breath.value);
        final d = _depth(_drop.value) * _dropDepth;
        // A little brighter while it hangs.
        final glow = math.max(t, d / _dropDepth);
        // Night: the icon itself turns gold. Day: a navy icon on a pulsing
        // cream halo, which reads against the amber sky.
        final onLight = widget.onLight;
        final thread = onLight ? _navy : _gold;
        final halo = onLight ? _cream : _gold;
        return Transform.rotate(
          angle: _swing(_drop.value),
          alignment: Alignment.topCenter,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (d > 0.5)
                Positioned(
                  top: 2,
                  child: Container(
                    width: 1.1,
                    height: d + 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          thread.withValues(alpha: onLight ? 0.25 : 0.15),
                          thread.withValues(alpha: onLight ? 0.85 : 0.75),
                        ],
                      ),
                    ),
                  ),
                ),
              Transform.translate(
                offset: Offset(0, d),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: onLight
                            ? _cream.withValues(alpha: 0.35 + 0.4 * glow)
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: halo.withValues(
                              alpha: (onLight ? 0.7 : 0.42) * glow,
                            ),
                            blurRadius: 14,
                            spreadRadius: onLight ? 2 : 1,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      widget.icon,
                      size: 21,
                      color: onLight
                          ? _navy
                          : Color.lerp(widget.color, _gold, glow),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NextPrayerPreview extends StatelessWidget {
  const _NextPrayerPreview({
    required this.label,
    required this.arabic,
    required this.name,
    required this.time,
    required this.accentColor,
    required this.textColor,
    required this.isDayTime,
  });

  final String label;
  final String arabic;
  final String name;
  final String time;
  final Color accentColor;
  final Color textColor;
  final bool isDayTime;

  @override
  Widget build(BuildContext context) {
    final rule = Container(
      width: 34,
      height: 1,
      color: accentColor.withValues(alpha: 0.45),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            rule,
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: GoogleFonts.manrope(
                    color: textColor.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            rule,
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _arabicScriptLocale(context) ? name : arabic,
          style: GoogleFonts.amiri(
            fontSize: 34,
            height: 1,
            color: accentColor.withValues(alpha: 0.9),
          ),
        ),
        if (!_arabicScriptLocale(context)) ...[
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            name,
            maxLines: 1,
            style: GoogleFonts.cinzel(
              color: accentColor.withValues(alpha: 0.9),
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.8,
            ),
          ),
        ),
        ],
        Text(
          time,
          style: GoogleFonts.manrope(
            color: textColor.withValues(alpha: 0.85),
            fontSize: 24,
            fontWeight: isDayTime ? FontWeight.w500 : FontWeight.w300,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _ActivePrayerCard extends StatelessWidget {
  const _ActivePrayerCard({
    this.label,
    required this.prayerName,
    required this.prayerArabic,
    required this.time,
    required this.nextInfo,
    required this.icon,
    required this.palette,
  });

  final String? label;
  final String prayerName;
  final String prayerArabic;
  final String time;
  final String nextInfo;
  final IconData icon;
  final _PhasePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: palette.activeCardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: palette.accentColor.withValues(alpha: 0.74),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.accentColor.withValues(alpha: 0.18),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              children: [
                if (label != null) ...[
                  Text(
                    label!,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: palette.activeCardTextColor.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: palette.accentColor, size: 30),
                    Column(
                      children: [
                        Text(
                          _arabicScriptLocale(context)
                              ? prayerName
                              : prayerArabic,
                          style: GoogleFonts.amiri(
                            fontSize: 30,
                            color: palette.activeCardTextColor,
                            height: 1,
                          ),
                        ),
                        if (!_arabicScriptLocale(context))
                        Text(
                          prayerName.toLocaleUpperCase(context),
                          style: GoogleFonts.cinzel(
                            fontSize: 30,
                            color: palette.accentColor,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 30),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: GoogleFonts.manrope(
                    fontSize: 36,
                    color: palette.activeCardTextColor,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.chipBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    nextInfo,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: palette.activeCardTextColor.withValues(
                        alpha: 0.85,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RamadanHangingDecor extends StatelessWidget {
  const _RamadanHangingDecor({
    required this.animationValue,
    required this.accentColor,
    required this.ornaments,
  });

  final double animationValue;
  final Color accentColor;
  final List<_OrnamentConfig> ornaments;

  @override
  Widget build(BuildContext context) {
    final pulse = 0.45 + (0.3 * math.sin(animationValue * math.pi * 2));

    return SizedBox(
      height: 174,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            clipBehavior: Clip.none,
            children: ornaments.map((item) {
              final x = (constraints.maxWidth * item.xFactor) - (item.iconSize);
              return Positioned(
                left: x,
                top: 0,
                child: _HangingOrnament(
                  icon: item.icon,
                  accentColor: accentColor,
                  pulse: pulse,
                  lineHeight: item.lineHeight,
                  iconSize: item.iconSize,
                  onTap: item.onTap,
                  tooltip: item.tooltip,
                  animationValue: animationValue,
                  phaseShift: item.phaseShift,
                  motionAmplitude: item.motionAmplitude,
                  speedFactor: item.speedFactor,
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _OrnamentConfig {
  const _OrnamentConfig({
    required this.xFactor,
    required this.lineHeight,
    required this.iconSize,
    required this.icon,
    required this.phaseShift,
    required this.motionAmplitude,
    required this.speedFactor,
    this.onTap,
    this.tooltip,
  });

  final double xFactor;
  final double lineHeight;
  final double iconSize;
  final IconData icon;
  final double phaseShift;
  final double motionAmplitude;
  final double speedFactor;
  final VoidCallback? onTap;
  final String? tooltip;
}

class _HangingOrnament extends StatelessWidget {
  const _HangingOrnament({
    required this.icon,
    required this.accentColor,
    required this.pulse,
    required this.iconSize,
    required this.lineHeight,
    required this.animationValue,
    required this.phaseShift,
    required this.motionAmplitude,
    required this.speedFactor,
    this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final Color accentColor;
  final double pulse;
  final double iconSize;
  final double lineHeight;
  final double animationValue;
  final double phaseShift;
  final double motionAmplitude;
  final double speedFactor;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final sweep = _continuousSweep((animationValue * speedFactor) + phaseShift);
    final animatedLineHeight = (lineHeight + (sweep * motionAmplitude)).clamp(
      36.0,
      180.0,
    );

    final iconWidget = Icon(
      icon,
      size: iconSize,
      color: accentColor.withValues(alpha: 0.78 + pulse * 0.2),
      shadows: [
        Shadow(
          color: accentColor.withValues(alpha: 0.26 + pulse * 0.22),
          blurRadius: 10 + pulse * 5,
        ),
      ],
    );

    final hangingBody = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 1.1,
          height: animatedLineHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.5),
                accentColor.withValues(alpha: 0.16 + pulse * 0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(height: 4),
        iconWidget,
      ],
    );

    final interactive = onTap != null
        ? InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: hangingBody,
            ),
          )
        : hangingBody;

    if (tooltip == null) {
      return interactive;
    }
    return Tooltip(message: tooltip!, child: interactive);
  }

  double _continuousSweep(double t) {
    final v = t % 1.0;
    if (v < 0.5) {
      return (v * 4) - 1;
    }
    return 3 - (v * 4);
  }
}

class _InactivePrayerRow extends StatelessWidget {
  const _InactivePrayerRow({
    required this.prayerName,
    required this.time,
    required this.icon,
    required this.faded,
    required this.textColor,
    this.fadedOpacity = 0.55,
  });

  final String prayerName;
  final String time;
  final IconData icon;
  final bool faded;
  final Color textColor;
  final double fadedOpacity;

  @override
  Widget build(BuildContext context) {
    final color = faded ? textColor.withValues(alpha: fadedOpacity) : textColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 14),
              Text(
                prayerName.toLocaleUpperCase(context),
                style: GoogleFonts.cinzel(
                  color: color,
                  fontSize: 22,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          Text(
            time,
            style: GoogleFonts.manrope(
              color: color,
              fontSize: 30,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({
    required this.animationValue,
    required this.count,
    required this.color,
    required this.minRadius,
    required this.maxRadius,
    required this.maxOpacity,
    required this.style,
  });

  final double animationValue;
  final int count;
  final Color color;
  final double minRadius;
  final double maxRadius;
  final double maxOpacity;
  final _ParticleStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint();

    for (int i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final ySeed = random.nextDouble();
      final speed = style == _ParticleStyle.starfield
          ? 0.08 + random.nextDouble() * 0.22
          : 0.01 + random.nextDouble() * 0.03;
      final radius = minRadius + random.nextDouble() * (maxRadius - minRadius);
      final alphaBase = style == _ParticleStyle.starfield ? 0.12 : 0.06;
      final alpha = alphaBase + random.nextDouble() * maxOpacity;

      var y = ySeed;
      var xShift = 0.0;
      if (style == _ParticleStyle.starfield) {
        y = (ySeed - animationValue * speed) % 1.0;
        if (y < 0) {
          y += 1.0;
        }
      } else {
        y = (ySeed + animationValue * speed) % 1.0;
        xShift = math.sin((animationValue * math.pi * 2) + i) * 12.0;
      }

      paint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x + xShift, y * size.height), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.count != count ||
        oldDelegate.color != color ||
        oldDelegate.style != style;
  }
}

class _SacredPatternPainter extends CustomPainter {
  const _SacredPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const gap = 72.0;
    const r = 22.0;
    for (double y = -gap; y < size.height + gap; y += gap) {
      for (double x = -gap; x < size.width + gap; x += gap) {
        final center = Offset(x, y);
        canvas.drawCircle(center, r, paint);
        canvas.drawCircle(
          center,
          r * 2,
          paint..color = color.withValues(alpha: 0.4),
        );
        paint.color = color;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SacredPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _LightConePainter extends CustomPainter {
  const _LightConePainter({
    required this.color,
    required this.intensity,
    required this.isDayTime,
  });

  final Color color;
  final double intensity;
  final bool isDayTime;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final bottomY = size.height * 1.5;

    final paint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
      ..style = PaintingStyle.fill;

    _drawBeam(
      canvas,
      topCenter: Offset(centerX, -20),
      bottomCenter: Offset(centerX, bottomY),
      topWidth: 60,
      bottomWidth: 380,
      color: isDayTime
          ? Colors.white.withValues(alpha: 0.18)
          : color.withValues(alpha: 0.25 * intensity),
      paint: paint,
    );

    _drawBeam(
      canvas,
      topCenter: Offset(centerX - 15, -20),
      bottomCenter: Offset(centerX - 80, bottomY * 0.8),
      topWidth: 20,
      bottomWidth: 60,
      color: isDayTime
          ? Colors.white.withValues(alpha: 0.10)
          : color.withValues(alpha: 0.10 * intensity),
      paint: paint,
    );

    _drawBeam(
      canvas,
      topCenter: Offset(centerX + 15, -20),
      bottomCenter: Offset(centerX + 80, bottomY * 0.85),
      topWidth: 25,
      bottomWidth: 70,
      color: isDayTime
          ? Colors.white.withValues(alpha: 0.11)
          : color.withValues(alpha: 0.12 * intensity),
      paint: paint,
    );

    _drawBeam(
      canvas,
      topCenter: Offset(centerX, -50),
      bottomCenter: Offset(centerX, size.height * 0.6),
      topWidth: size.width * 0.4,
      bottomWidth: size.width * 0.8,
      color: isDayTime
          ? Colors.white.withValues(alpha: 0.05)
          : color.withValues(alpha: 0.05 * intensity),
      paint: Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
    );
  }

  void _drawBeam(
    Canvas canvas, {
    required Offset topCenter,
    required Offset bottomCenter,
    required double topWidth,
    required double bottomWidth,
    required Color color,
    required Paint paint,
  }) {
    final path = Path()
      ..moveTo(topCenter.dx - topWidth / 2, topCenter.dy)
      ..lineTo(topCenter.dx + topWidth / 2, topCenter.dy)
      ..lineTo(bottomCenter.dx + bottomWidth / 2, bottomCenter.dy)
      ..lineTo(bottomCenter.dx - bottomWidth / 2, bottomCenter.dy)
      ..close();

    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDayTime
          ? <Color>[
              Colors.white.withValues(alpha: 0.34),
              Colors.white.withValues(alpha: 0.08),
              Colors.transparent,
            ]
          : <Color>[color, color.withValues(alpha: 0.10), Colors.transparent],
      stops: const [0.0, 0.7, 1.0],
    ).createShader(path.getBounds());

    paint.shader = shader;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LightConePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.intensity != intensity ||
        oldDelegate.isDayTime != isDayTime;
  }
}

class _SlimDownArrowPainter extends CustomPainter {
  const _SlimDownArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final centerX = size.width / 2;
    final top = 2.0;
    final neckBottom = size.height - 10;
    final tipY = size.height - 3;

    canvas.drawLine(
      Offset(centerX, top),
      Offset(centerX, neckBottom),
      glowPaint,
    );
    canvas.drawLine(
      Offset(centerX, top),
      Offset(centerX, neckBottom),
      linePaint,
    );

    final chevron = Path()
      ..moveTo(centerX - 4.5, neckBottom - 2)
      ..lineTo(centerX, tipY)
      ..lineTo(centerX + 4.5, neckBottom - 2);

    canvas.drawPath(chevron, glowPaint);
    canvas.drawPath(chevron, linePaint);
  }

  @override
  bool shouldRepaint(covariant _SlimDownArrowPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ThinChevronDownPainter extends CustomPainter {
  const _ThinChevronDownPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(1.6, size.height * 0.36)
      ..lineTo(size.width / 2, size.height - 1.6)
      ..lineTo(size.width - 1.6, size.height * 0.36);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _ThinChevronDownPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _PrayerEntry {
  const _PrayerEntry(this.type, this.time);

  final PrayerType type;
  final DateTime time;
}

class _TimingModel {
  const _TimingModel({
    required this.activePrayer,
    required this.activePrayerTime,
    required this.nextPrayer,
    required this.nextPrayerTime,
    required this.timeUntilNext,
  });

  final PrayerType activePrayer;
  final DateTime activePrayerTime;
  final PrayerType nextPrayer;
  final DateTime nextPrayerTime;
  final Duration timeUntilNext;
}

enum _ThemePhase { night, dawnFajr, dawnMaghrib, day }

enum _ParticleStyle { starfield, dust }

/// Bottom-corner Premium entry. A refined Cinzel "PREMIUM" wordmark with a
/// small flourish (tinted to the day/night phase so it reads on both the gold
/// and navy backgrounds); once the entitlement is active it switches to the
/// "Supporter" shield artwork with a caption underneath.
class PremiumMedallion extends StatelessWidget {
  const PremiumMedallion({
    super.key,
    required this.isSupporter,
    required this.isDay,
  });

  final bool isSupporter;
  final bool isDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isSupporter) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/supporter_shield.png', height: 46),
          const SizedBox(height: 2),
          Text(
            l10n.supporterBadge.toLocaleUpperCase(context),
            style: GoogleFonts.cinzel(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: const Color(0xFFFFD98F),
            ),
          ),
        ],
      );
    }
    // Deep gold on the light daytime background, warm gold on the navy night.
    final color = isDay ? const Color(0xFF6E4E17) : const Color(0xFFE7C67E);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          // Brand name: plain casing so Turkish doesn't turn it into "PREMİUM".
          l10n.premium.toUpperCase(),
          style: GoogleFonts.cinzel(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
            color: color,
          ),
        ),
        const SizedBox(height: 3),
        CustomPaint(
          size: const Size(58, 7),
          painter: _PremiumFlourish(color),
        ),
      ],
    );
  }
}

class _PremiumFlourish extends CustomPainter {
  const _PremiumFlourish(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(0, size.height * 0.3)
      ..quadraticBezierTo(
        size.width / 2,
        size.height * 1.3,
        size.width,
        size.height * 0.3,
      );
    canvas.drawPath(path, stroke);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.85),
      1.5,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _PremiumFlourish oldDelegate) =>
      oldDelegate.color != color;
}

class _PhasePalette {
  const _PhasePalette({
    required this.backgroundColors,
    this.backgroundStops,
    required this.accentColor,
    required this.primaryTextColor,
    required this.topMetaColor,
    required this.chipBackground,
    required this.chipBorder,
    required this.bottomDateColor,
    required this.bottomMetaColor,
    required this.listOverlayColor,
    required this.activeCardColor,
    required this.activeCardTextColor,
    required this.inactiveTextColor,
    required this.passedInactiveTextColor,
    required this.coneColor,
    required this.coneIntensity,
    required this.particleColor,
    required this.particleCount,
    required this.particleMinRadius,
    required this.particleMaxRadius,
    required this.particleMaxOpacity,
    required this.particleStyle,
    this.showPattern = false,
    this.patternOpacity = 0.0,
    this.patternColor = Colors.transparent,
    this.titleShadowOpacity = 0.0,
  });

  final List<Color> backgroundColors;
  final List<double>? backgroundStops;
  final Color accentColor;
  final Color primaryTextColor;
  final Color topMetaColor;
  final Color chipBackground;
  final Color chipBorder;
  final Color bottomDateColor;
  final Color bottomMetaColor;
  final Color listOverlayColor;
  final Color activeCardColor;
  final Color activeCardTextColor;
  final Color inactiveTextColor;
  final Color passedInactiveTextColor;
  final Color coneColor;
  final double coneIntensity;
  final Color particleColor;
  final int particleCount;
  final double particleMinRadius;
  final double particleMaxRadius;
  final double particleMaxOpacity;
  final _ParticleStyle particleStyle;
  final bool showPattern;
  final double patternOpacity;
  final Color patternColor;
  final double titleShadowOpacity;
}
