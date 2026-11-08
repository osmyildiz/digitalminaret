import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/dhikr_missions.dart';
import 'alarm_theme.dart';

/// The "count a dhikr to stop the alarm" mission, full screen.
///
/// Every touch on the upper part of the screen counts one. Tapping faster
/// than the dhikr can be said ([DhikrMission.maxTapsPer10s] inside 10 s)
/// resets the count to zero. When the target is reached [onCompleted] fires
/// (the caller silences the alarm) and a completion card with a Qurb
/// referral replaces the counter; its close button calls [onClose].
class DhikrMissionView extends StatefulWidget {
  const DhikrMissionView({
    super.key,
    required this.dhikr,
    required this.headline,
    required this.clock,
    required this.subline,
    required this.emergency,
    required this.snoozeLabel,
    required this.onSnooze,
    required this.onTap,
    required this.onCompleted,
    required this.onClose,
    this.flash,
    this.now = DateTime.now,
  });

  final DhikrMission dhikr;

  /// "Tahajjud" / "Fajr" headline, the live clock, and the time-left line.
  final String headline;
  final String clock;
  final String subline;

  /// Last minutes before the deadline: tint the screen red.
  final bool emergency;

  final String snoozeLabel;

  /// Null when snoozing isn't allowed any more.
  final VoidCallback? onSnooze;

  /// Any counted touch (the ring screen uses it to lower the alarm volume).
  final VoidCallback onTap;
  final VoidCallback onCompleted;
  final VoidCallback onClose;

  /// A message from the ring screen (e.g. "snooze denied").
  final String? flash;
  final DateTime Function() now;

  @override
  State<DhikrMissionView> createState() => _DhikrMissionViewState();
}

class _DhikrMissionViewState extends State<DhikrMissionView>
    with SingleTickerProviderStateMixin {
  late DhikrCounter _counter = DhikrCounter(widget.dhikr);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );
  bool _tooFast = false;
  bool _done = false;
  Timer? _warningTimer;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void didUpdateWidget(DhikrMissionView old) {
    super.didUpdateWidget(old);
    if (old.dhikr.id != widget.dhikr.id) {
      _counter = DhikrCounter(widget.dhikr);
    }
  }

  @override
  void dispose() {
    _warningTimer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _onTouch() {
    if (_done) return;
    widget.onTap();
    final result = _counter.tap(widget.now());
    switch (result) {
      case DhikrTapResult.counted:
        HapticFeedback.selectionClick();
        _pulse.forward(from: 0);
        // A tap that counts clears the warning once the user slowed down.
        setState(() {});
      case DhikrTapResult.reset:
        HapticFeedback.heavyImpact();
        _warningTimer?.cancel();
        _warningTimer = Timer(const Duration(seconds: 4), () {
          if (mounted) setState(() => _tooFast = false);
        });
        setState(() => _tooFast = true);
      case DhikrTapResult.completed:
        HapticFeedback.mediumImpact();
        setState(() => _done = true);
        widget.onCompleted();
    }
  }

  /// Turkish reading for Turkish, Latin transliteration for the other
  /// Latin-script locales, nothing for Arabic-script readers.
  String? _reading(String lang) => switch (lang) {
        'tr' => widget.dhikr.readingTr,
        'ar' || 'fa' || 'ur' => null,
        _ => widget.dhikr.readingLatin,
      };

  String _meaning() => switch (widget.dhikr.id) {
        1 => _l10n.paDhikrMeaning1,
        2 => _l10n.paDhikrMeaning2,
        3 => _l10n.paDhikrMeaning3,
        4 => _l10n.paDhikrMeaning4,
        5 => _l10n.paDhikrMeaning5,
        6 => _l10n.paDhikrMeaning6,
        7 => _l10n.paDhikrMeaning7,
        8 => _l10n.paDhikrMeaning8,
        9 => _l10n.paDhikrMeaning9,
        _ => _l10n.paDhikrMeaning10,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(widget.dhikr.background, fit: BoxFit.cover),
          // Darken for legibility: heavier at the top (clock) and bottom
          // (counter), lighter in the middle so the picture still shows.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.70),
                  Colors.black.withValues(alpha: 0.38),
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.88),
                ],
                stops: const [0, 0.35, 0.6, 1],
              ),
            ),
          ),
          if (widget.emergency)
            ColoredBox(color: const Color(0xFF5A0E12).withValues(alpha: 0.45)),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              child: _done ? _completion() : _counterLayout(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _counterLayout() {
    final lang = Localizations.localeOf(context).languageCode;
    final reading = _reading(lang);
    final meaning = _meaning();
    return Column(
      key: const ValueKey('counter'),
      children: [
        Expanded(
          // Listener (not a tap recognizer) so every finger-down counts at
          // once, with no gesture-arena delay.
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => _onTouch(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                children: [
                  _header(),
                  const Spacer(),
                  Text(
                    widget.dhikr.arabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.amiri(
                      color: Colors.white,
                      fontSize: widget.dhikr.arabic.length > 30 ? 30 : 40,
                      height: 1.7,
                      fontWeight: FontWeight.w700,
                      shadows: _shadow,
                    ),
                  ),
                  if (reading != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      reading,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        color: kAlarmGoldBright,
                        fontSize: 17,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        shadows: _shadow,
                      ),
                    ),
                  ],
                  if (meaning.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      meaning,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        color: kAlarmText.withValues(alpha: 0.82),
                        fontSize: 14,
                        height: 1.4,
                        shadows: _shadow,
                      ),
                    ),
                  ],
                  const Spacer(),
                  _gauge(),
                  const SizedBox(height: 16),
                  // Minimum height so the warning swapping in for the hint
                  // doesn't shift the Arabic text above (a longer
                  // translation may still grow it rather than overflow).
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 76),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _tooFast ? _warning() : _hint(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
        _snoozeBar(),
      ],
    );
  }

  static const List<Shadow> _shadow = [
    Shadow(color: Color(0xAA000000), blurRadius: 12),
  ];

  Widget _header() {
    return Column(
      children: [
        Text(
          widget.headline,
          textAlign: TextAlign.center,
          style: GoogleFonts.cinzel(
            color: kAlarmGoldBright,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            shadows: _shadow,
          ),
        ),
        Text(
          widget.clock,
          style: GoogleFonts.manrope(
            color: Colors.white,
            fontSize: 34,
            fontWeight: FontWeight.w800,
            shadows: _shadow,
          ),
        ),
        Text(
          widget.subline,
          style: GoogleFonts.manrope(
            color: kAlarmTextDim,
            fontSize: 13.5,
            shadows: _shadow,
          ),
        ),
        if (widget.emergency) ...[
          const SizedBox(height: 8),
          Text(
            _l10n.paRingEmergency,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: const Color(0xFFFF8A8A),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
  }

  Widget _gauge() {
    const size = 190.0;
    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 1.05).animate(
        CurvedAnimation(parent: _pulse, curve: Curves.easeOut),
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.35),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size - 8,
              height: size - 8,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _counter.progress),
                duration: const Duration(milliseconds: 200),
                builder: (_, v, __) => CircularProgressIndicator(
                  value: v,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white.withValues(alpha: 0.10),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _tooFast ? const Color(0xFFFFA45C) : kAlarmGold,
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_counter.count}',
                  style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 64,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '/ ${widget.dhikr.target}',
                  style: GoogleFonts.manrope(
                    color: kAlarmTextDim,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _hint() {
    return Column(
      key: const ValueKey('hint'),
      children: [
        Text(
          _l10n.paDhikrTapHint,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: kAlarmText,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          _l10n.paDhikrPace(widget.dhikr.maxTapsPer10s),
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(color: kAlarmTextFaint, fontSize: 12.5),
        ),
      ],
    );
  }

  Widget _warning() {
    return Container(
      key: const ValueKey('warning'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF3A1A06).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x99FFA45C)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.speed_rounded, color: Color(0xFFFFA45C), size: 20),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              _l10n.paDhikrTooFast,
              style: GoogleFonts.manrope(
                color: const Color(0xFFFFD2A8),
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _snoozeBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Column(
        children: [
          if (widget.flash != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                widget.flash!,
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: const Color(0xFFFFC66D),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          TextButton(
            onPressed: widget.onSnooze,
            child: Text(
              widget.snoozeLabel,
              style: GoogleFonts.manrope(
                color: widget.onSnooze == null
                    ? kAlarmTextFaint
                    : kAlarmGoldBright.withValues(alpha: 0.85),
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _completion() {
    return Padding(
      key: const ValueKey('done'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kAlarmGold.withValues(alpha: 0.16),
              border: Border.all(color: kAlarmGold.withValues(alpha: 0.6)),
            ),
            child: const Icon(Icons.check_rounded, color: kAlarmGold, size: 46),
          ),
          const SizedBox(height: 22),
          Text(
            widget.dhikr.arabic,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              color: kAlarmText.withValues(alpha: 0.8),
              fontSize: 22,
              height: 1.6,
              shadows: _shadow,
            ),
          ),
          Text(
            '${widget.dhikr.target} / ${widget.dhikr.target}',
            style: GoogleFonts.manrope(
              color: kAlarmGold,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _l10n.paDhikrDoneTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.cinzel(
              color: kAlarmGoldBright,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              shadows: _shadow,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _l10n.paDhikrDoneBody,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: kAlarmText,
              fontSize: 15,
              height: 1.4,
              shadows: _shadow,
            ),
          ),
          const Spacer(),
          _qurbCard(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: widget.onClose,
              style: FilledButton.styleFrom(
                backgroundColor: kAlarmGoldBright,
                foregroundColor: const Color(0xFF06101F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                _l10n.paDhikrClose,
                style: GoogleFonts.manrope(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qurbCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1526).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kAlarmGold.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: kAlarmGold.withValues(alpha: 0.14),
            ),
            child: const Icon(Icons.blur_circular_rounded,
                color: kAlarmGold, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _l10n.paDhikrQurbTitle,
                  style: GoogleFonts.manrope(
                    color: kAlarmText,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _l10n.paDhikrQurbBody,
                  style: GoogleFonts.manrope(
                    color: kAlarmTextDim,
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: _openQurb,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              side: BorderSide(color: kAlarmGold.withValues(alpha: 0.6)),
            ),
            child: Text(
              _l10n.paDhikrQurbButton,
              style: GoogleFonts.manrope(
                color: kAlarmGoldBright,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openQurb() async {
    final url = Platform.isIOS
        ? AppConstants.qurbIosStoreUrl
        : AppConstants.qurbAndroidStoreUrl;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}
