import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../application/holy_day_prefs.dart';
import '../domain/holy_days.dart';
import 'holy_day_labels.dart';
import 'holy_day_scene.dart';
import '../../../core/dev/store_shot.dart';
import '../../../core/time/date_time_provider.dart';

/// What the user chose on the greeting screen.
enum HolyDayAction { setNightAlarm }

/// Full-screen greeting for a holy night or day (Diyanet calendar, see
/// holy_days.dart). Shown once on the first app open of that day
/// ([maybeShowHolyDaySplash]). Greeting and a gentle invitation only: no
/// verse, hadith or claims about merit.
class HolyDayScreen extends StatefulWidget {
  const HolyDayScreen({super.key, required this.day, this.canSetAlarm = true});

  final DateTime day;

  /// Whether the "set an alarm for tonight" button is offered (needs a
  /// saved location for the night window).
  final bool canSetAlarm;

  @override
  State<HolyDayScreen> createState() => _HolyDayScreenState();
}

class _HolyDayScreenState extends State<HolyDayScreen>
    with TickerProviderStateMixin {
  // Scattered light → gathers into the sign → wave → lanterns → text.
  late final AnimationController _intro;
  late final AnimationController _sway;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6400),
    )..forward();
    _sway = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _intro.dispose();
    _sway.dispose();
    super.dispose();
  }

  Widget _reveal(double from, Widget child) {
    final anim = CurvedAnimation(
      parent: _intro,
      curve: Interval(from, math.min(1.0, from + 0.16), curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  static HolyDayPalette _paletteFor(HolyDayKind k) => switch (k) {
    HolyDayKind.eidFitr || HolyDayKind.eidAdha => HolyDayPalette.day,
    HolyDayKind.hijriNewYear ||
    HolyDayKind.ashura ||
    HolyDayKind.threeMonths => HolyDayPalette.dusk,
    _ => HolyDayPalette.night,
  };

  static IconData _emblemFor(HolyDayKind k) => switch (k) {
    HolyDayKind.kadir => FlutterIslamicIcons.solidQuran,
    HolyDayKind.eidAdha => FlutterIslamicIcons.solidKaaba,
    HolyDayKind.ramadanStart ||
    HolyDayKind.eidFitr ||
    HolyDayKind.hijriNewYear ||
    HolyDayKind.ashura => FlutterIslamicIcons.solidCrescentMoon,
    _ => FlutterIslamicIcons.solidLantern,
  };

  static const _emblemCenter = Offset(0.5, 0.29);

  static bool _lanterns(HolyDayKind k) =>
      k == HolyDayKind.ramadanStart ||
      k == HolyDayKind.kadir ||
      k == HolyDayKind.eidFitr;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = holyDaysOn(widget.day);
    final h = primaryHolyDayOn(widget.day);
    if (h == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }
    final threeMonthsToo =
        h.kind != HolyDayKind.threeMonths &&
        all.any((e) => e.kind == HolyDayKind.threeMonths);
    final palette = _paletteFor(h.kind);
    final isDay = palette.isDay;
    // Same text colours as Home's night / day phases.
    final ink = isDay ? const Color(0xFF14233D) : const Color(0xFFEFF3FF);
    final meta = isDay ? const Color(0xFF5A3C1D) : const Color(0xFFCFD7F0);
    final gold = isDay ? const Color(0xFFA66722) : const Color(0xFFFFD98F);
    final goldBright = isDay
        ? const Color(0xFF7A4A14)
        : const Color(0xFFFFE6A8);
    final shade = palette.background.last;
    final offerAlarm = widget.canSetAlarm && h.kind.isNight;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: palette.background.first,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              // Tap skips the animation to its end.
              onTap: () => _intro.value < 1 ? _intro.value = 1 : null,
              child: HolyDayScene(
                intro: _intro,
                palette: palette,
                emblem: _emblemFor(h.kind),
                emblemCenter: _emblemCenter,
              ),
            ),
          ),
          if (_lanterns(h.kind)) ..._buildLanterns(size, gold),
          // Fade the lower part into the background so the text reads.
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _intro,
                  curve: const Interval(0.5, 0.66, curve: Curves.easeOut),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        shade.withValues(alpha: 0),
                        shade.withValues(alpha: 0),
                        shade.withValues(alpha: 0.85),
                        shade.withValues(alpha: 0.97),
                      ],
                      stops: const [0.0, 0.44, 0.56, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(32, 0, 32, 12),
              child: Column(
                children: [
                  // Text starts just under the ground line of the scene.
                  SizedBox(
                    height: math.max(
                      0.0,
                      size.height * 0.5 - MediaQuery.paddingOf(context).top,
                    ),
                  ),
                  _reveal(
                    0.6,
                    Text(
                      holyDayWhen(l10n, h).toLocaleUpperCaseSafe(l10n),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        letterSpacing: 2.6,
                        fontWeight: FontWeight.w600,
                        color: meta.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _reveal(
                    0.63,
                    Text(
                      holyDayName(l10n, h.kind).toLocaleUpperCaseSafe(l10n),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cinzel(
                        fontSize: 30,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: goldBright,
                        shadows: [
                          Shadow(
                            color: gold.withValues(alpha: isDay ? 0.15 : 0.45),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _reveal(0.66, _Flourish(color: gold)),
                  const SizedBox(height: 12),
                  _reveal(
                    0.68,
                    Text(
                      holyDayGreeting(l10n, h.kind),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 20,
                        height: 1.3,
                        fontWeight: FontWeight.w300,
                        color: ink,
                      ),
                    ),
                  ),
                  if (threeMonthsToo) ...[
                    const SizedBox(height: 10),
                    _reveal(
                      0.71,
                      Text(
                        l10n.holyDayThreeMonthsBegan,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: gold,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _reveal(
                    0.73,
                    Text(
                      h.kind.isNight
                          ? l10n.holyDayBodyNight
                          : l10n.holyDayBodyDay,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        height: 1.55,
                        color: ink.withValues(alpha: 0.72),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _reveal(
                    0.79,
                    Column(
                      children: [
                        _GoldPill(
                          isDay: isDay,
                          icon: offerAlarm
                              ? Icons.alarm_rounded
                              : Icons.arrow_forward_rounded,
                          label: offerAlarm
                              ? l10n.holyDaySetNightAlarm
                              : l10n.holyDayContinue,
                          onTap: () => Navigator.of(context).pop(
                            offerAlarm ? HolyDayAction.setNightAlarm : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (offerAlarm)
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: ink.withValues(alpha: 0.75),
                              textStyle: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(l10n.holyDayContinue),
                          )
                        else
                          const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Home's Ramadan decor: lanterns hanging on thin lines that drop in and
  /// sway.
  List<Widget> _buildLanterns(Size size, Color gold) {
    const specs = [
      (0.30, 0.10, FlutterIslamicIcons.solidLantern, 0.1),
      (0.40, 0.16, FlutterIslamicIcons.solidCrescentMoon, 0.55),
      (0.60, 0.14, FlutterIslamicIcons.solidLantern, 0.3),
      (0.70, 0.085, Icons.star_rounded, 0.8),
    ];
    return [
      for (final (x, len, icon, phase) in specs)
        Positioned(
          left: size.width * x - 10,
          top: 0,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: Listenable.merge([_intro, _sway]),
              builder: (context, _) {
                final drop = Curves.easeOutBack.transform(
                  ((_intro.value - 0.52 - phase * 0.08) / 0.16).clamp(0.0, 1.0),
                );
                final sway = math.sin((_sway.value + phase) * 2 * math.pi);
                final line = size.height * len * drop + sway * 4;
                return Opacity(
                  opacity: drop.clamp(0.0, 1.0),
                  child: SizedBox(
                    width: 20,
                    child: Column(
                      children: [
                        Container(
                          width: 1.1,
                          height: math.max(0, line),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.45),
                                gold.withValues(alpha: 0.35),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Icon(
                          icon,
                          size: 16,
                          color: gold.withValues(alpha: 0.9),
                          shadows: [
                            Shadow(
                              color: gold.withValues(alpha: 0.5),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
    ];
  }
}

/// A thin gold rule with a small diamond, between title and greeting.
class _Flourish extends StatelessWidget {
  const _Flourish({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget rule(bool left) => Container(
      width: 46,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: left
              ? [color.withValues(alpha: 0), color.withValues(alpha: 0.8)]
              : [color.withValues(alpha: 0.8), color.withValues(alpha: 0)],
        ),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        rule(true),
        const SizedBox(width: 8),
        Transform.rotate(
          angle: math.pi / 4,
          child: Container(width: 5, height: 5, color: color),
        ),
        const SizedBox(width: 8),
        rule(false),
      ],
    );
  }
}

/// Primary button in the app's gold-on-night style (navy on day).
class _GoldPill extends StatelessWidget {
  const _GoldPill({
    required this.isDay,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool isDay;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isDay ? const Color(0xFFFFE6A8) : const Color(0xFF0B1426);
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            colors: isDay
                ? const [Color(0xFF1B2D4C), Color(0xFF14233D)]
                : const [Color(0xFFFFE6A8), Color(0xFFFFD98F)],
          ),
          boxShadow: [
            BoxShadow(
              color: (isDay ? const Color(0xFF14233D) : const Color(0xFFFFD98F))
                  .withValues(alpha: 0.28),
              blurRadius: 22,
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      color: fg,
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

extension on String {
  /// Upper-case with Turkish dotted İ where the locale needs it.
  String toLocaleUpperCaseSafe(AppLocalizations l10n) =>
      l10n.localeName.startsWith('tr')
      ? replaceAll('i', 'İ').toUpperCase()
      : toUpperCase();
}

/// If today is a holy day and the greeting has not been shown today, opens
/// it and waits for it to close. Returns whether it was shown and what the
/// user chose. Called from Home's first frame.
Future<({bool shown, HolyDayAction? action})> maybeShowHolyDaySplash(
  BuildContext context, {
  bool canSetAlarm = true,
  DateTime? now,
}) async {
  // Dev-only: --dart-define=FORCE_HOLY_DAY=2027-01-04 shows that day's
  // greeting on every launch, for checking it on a simulator.
  const forcedDefine = String.fromEnvironment('FORCE_HOLY_DAY');
  final forced =
      forcedDefine.isNotEmpty ? forcedDefine : StoreShot.holyDay;
  final today = forced.isNotEmpty
      ? DateTime.parse(forced)
      : (now ?? appNow());
  if (primaryHolyDayOn(today) == null) return (shown: false, action: null);
  const store = HolyDaySplashStore();
  if (forced.isEmpty && await store.shownOn(today)) {
    return (shown: false, action: null);
  }
  await store.markShown(today);
  if (!context.mounted) return (shown: false, action: null);
  final action = await Navigator.of(context).push<HolyDayAction>(
    PageRouteBuilder<HolyDayAction>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) =>
          HolyDayScreen(day: today, canSetAlarm: canSetAlarm),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    ),
  );
  return (shown: true, action: action);
}
