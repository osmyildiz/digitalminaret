import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/dev/store_shot.dart';
import '../../../l10n/app_localizations.dart';
import '../data/sink_service.dart';
import '../domain/sink_match.dart';
import 'alarm_theme.dart';

/// The "go to the sink" mission, full screen, in two steps:
///
///  1. Photograph the sink from the angle of the saved photos (live camera
///     only). After [kSinkPhotoTriesBeforeSkip] wrong photos the user may go
///     on to step 2 anyway, so a dark room never traps them.
///  2. Let the water run: the microphone listens while the alarm is quiet
///     ([onQuiet]); [kWaterNeeded] of water stops it. A round without water
///     brings the alarm back; after [waterTriesBeforeDismiss] rounds (one if
///     the photo was recognized, else three) a plain stop button appears.
///
/// Without saved photos, or when the microphone is refused, the screen
/// offers a plain stop button instead (the alarm must never trap anyone).
class SinkMissionView extends StatefulWidget {
  const SinkMissionView({
    super.key,
    required this.headline,
    required this.clock,
    required this.subline,
    required this.emergency,
    required this.snoozeLabel,
    required this.onSnooze,
    required this.onStarted,
    required this.onQuiet,
    required this.onCompleted,
    required this.onClose,
    this.flash,
    this.service,
  });

  final String headline;
  final String clock;
  final String subline;
  final bool emergency;
  final String snoozeLabel;
  final VoidCallback? onSnooze;

  /// The user did something (opened the camera): they are up.
  final VoidCallback onStarted;

  /// true while listening for water (silence the alarm), false after.
  final ValueChanged<bool> onQuiet;

  /// The mission is done (or skipped by the plain stop button): silence the
  /// alarm; [onClose] follows from the completion card.
  final VoidCallback onCompleted;
  final VoidCallback onClose;
  final String? flash;
  final SinkService? service;

  @override
  State<SinkMissionView> createState() => _SinkMissionViewState();
}

enum _Phase { loading, notSetUp, photo, checking, water, done }

class _SinkMissionViewState extends State<SinkMissionView>
    with SingleTickerProviderStateMixin {
  late final SinkService _sink = widget.service ?? SinkService.instance;
  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  _Phase _phase = _Phase.loading;
  List<File> _refs = const [];
  double _limit = SinkService.instance.scale.min;
  int _wrongPhotos = 0;
  bool _recognized = false;
  String? _notice;
  bool _cameraDenied = false;

  StreamSubscription<WaterReading>? _waterSub;
  Timer? _waterTimer;
  WaterTracker _water = WaterTracker();
  double _waterLevel = 0;
  bool _listening = false;
  int _dryRounds = 0;
  bool _micDenied = false;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (StoreShot.enabled) {
      // Store screenshot: the water step mid-way, no microphone.
      setState(() {
        _phase = _Phase.water;
        _recognized = true;
        _listening = true;
        _waterLevel = 0.62;
      });
      return;
    }
    final supported = await _sink.isSupported();
    final refs = supported ? await _sink.references() : const <File>[];
    final limit = await _sink.matchLimit();
    if (!mounted) return;
    setState(() {
      _refs = refs;
      _limit = limit;
      _phase = refs.isEmpty ? _Phase.notSetUp : _Phase.photo;
    });
  }

  @override
  void dispose() {
    _stopListening(resumeAlarm: false);
    _ripple.dispose();
    super.dispose();
  }

  // --- step 1: photo -------------------------------------------------------

  Future<void> _openCamera() async {
    widget.onStarted();
    final target = await _sink.scratchFile(
      'ring_${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      final ok = await _sink.capture(target);
      if (!ok || !mounted) return;
      setState(() {
        _phase = _Phase.checking;
        _notice = null;
      });
      final distances = await _sink.distances(target, _refs);
      if (!mounted) return;
      if (isSinkMatch(distances, _limit)) {
        HapticFeedback.mediumImpact();
        setState(() => _recognized = true);
        _startWater();
      } else {
        HapticFeedback.heavyImpact();
        setState(() {
          _wrongPhotos++;
          _phase = _Phase.photo;
          _notice = _l10n.paSinkNoMatch;
        });
      }
    } on SinkException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.photo;
        if (e.failure == SinkFailure.cameraDenied) {
          _cameraDenied = true;
          _notice = _l10n.paSinkCameraDenied;
        }
      });
    } finally {
      try {
        if (await target.exists()) await target.delete();
      } catch (_) {}
    }
  }

  // --- step 2: water -------------------------------------------------------

  void _startWater() {
    _stopListening(resumeAlarm: false);
    setState(() {
      _phase = _Phase.water;
      _water = WaterTracker();
      _waterLevel = 0;
      _listening = true;
      _notice = null;
    });
    widget.onQuiet(true);
    _waterSub = _sink.water().listen(
      (r) {
        if (!mounted) return;
        final done = _water.add(r.water, DateTime.now());
        setState(() => _waterLevel = r.water);
        if (done) _complete();
      },
      onError: (Object e) {
        if (!mounted) return;
        final denied =
            e is SinkException && e.failure == SinkFailure.micDenied;
        _stopListening(resumeAlarm: true);
        setState(() {
          _micDenied = denied;
          _dryRounds = kWaterTriesBeforeDismiss;
          _notice = denied ? _l10n.paSinkMicDenied : _l10n.paSinkNoWater;
        });
      },
    );
    _waterTimer = Timer(kWaterListenWindow, () {
      if (!mounted || _phase != _Phase.water) return;
      _stopListening(resumeAlarm: true);
      setState(() {
        _dryRounds++;
        _notice = _l10n.paSinkNoWater;
      });
    });
  }

  void _stopListening({required bool resumeAlarm}) {
    _waterTimer?.cancel();
    _waterTimer = null;
    _waterSub?.cancel();
    _waterSub = null;
    if (_listening) {
      _listening = false;
      if (resumeAlarm) widget.onQuiet(false);
    }
  }

  void _complete() {
    _stopListening(resumeAlarm: false);
    HapticFeedback.heavyImpact();
    widget.onCompleted();
    setState(() => _phase = _Phase.done);
  }

  // --- build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF041019),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF050B1C),
                  Color(0xFF07182E),
                  Color(0xFF0A2C40),
                  Color(0xFF06202E),
                ],
                stops: [0, 0.4, 0.75, 1],
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ripple,
              builder: (_, __) => CustomPaint(
                painter: _RipplePainter(
                  t: _ripple.value,
                  strength: _phase == _Phase.water
                      ? 0.35 + 0.65 * _waterLevel
                      : (_phase == _Phase.done ? 0.6 : 0.18),
                ),
              ),
            ),
          ),
          if (widget.emergency && _phase != _Phase.done)
            ColoredBox(color: const Color(0xFF5A0E12).withValues(alpha: 0.45)),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: _phase == _Phase.done ? _completion() : _missionLayout(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _missionLayout() {
    return Column(
      key: const ValueKey('mission'),
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              children: [
                _header(),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (_phase) {
                    _Phase.loading => const SizedBox(
                        key: ValueKey('loading'),
                        height: 120,
                      ),
                    _Phase.notSetUp => _notSetUp(),
                    _Phase.photo || _Phase.checking => _photoStep(),
                    _Phase.water => _waterStep(),
                    _Phase.done => const SizedBox.shrink(),
                  },
                ),
                const Spacer(),
              ],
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

  Widget _stepChip(int n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: kAlarmGold.withValues(alpha: 0.12),
        border: Border.all(color: kAlarmGold.withValues(alpha: 0.4)),
      ),
      child: Text(
        _l10n.paSinkStep(n),
        style: GoogleFonts.manrope(
          color: kAlarmGoldBright,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _title(String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          color: Colors.white,
          fontSize: 22,
          height: 1.25,
          fontWeight: FontWeight.w800,
          shadows: _shadow,
        ),
      );

  Widget _body(String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          color: kAlarmTextDim,
          fontSize: 14.5,
          height: 1.4,
          shadows: _shadow,
        ),
      );

  Widget _noticeBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF3A1A06).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x99FFA45C)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFFFFA45C), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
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

  Widget _primaryButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        label: Text(
          label,
          style: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: kAlarmGoldBright,
          foregroundColor: const Color(0xFF06101F),
          disabledBackgroundColor: kAlarmGold.withValues(alpha: 0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _secondaryButton(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          color: kAlarmGoldBright.withValues(alpha: 0.85),
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _dismissButton() => _primaryButton(
        icon: Icons.alarm_off_rounded,
        label: _l10n.paRingDismiss,
        onPressed: _complete,
      );

  Widget _notSetUp() {
    return Column(
      key: const ValueKey('notSetUp'),
      children: [
        const Icon(Icons.water_drop_rounded, color: kAlarmGold, size: 44),
        const SizedBox(height: 16),
        _body(_l10n.paSinkNotSetUp),
        const SizedBox(height: 22),
        _dismissButton(),
      ],
    );
  }

  Widget _photoStep() {
    final checking = _phase == _Phase.checking;
    return Column(
      key: const ValueKey('photo'),
      children: [
        _stepChip(1),
        const SizedBox(height: 14),
        _title(_l10n.paSinkGoTitle),
        const SizedBox(height: 8),
        _body(_l10n.paSinkGoBody),
        const SizedBox(height: 18),
        _referenceStrip(),
        const SizedBox(height: 22),
        if (_notice != null) ...[
          _noticeBox(_notice!),
          const SizedBox(height: 14),
        ],
        _primaryButton(
          icon: checking ? Icons.hourglass_top_rounded
              : Icons.photo_camera_rounded,
          label: checking ? _l10n.paSinkChecking : _l10n.paSinkOpenCamera,
          onPressed: checking || _cameraDenied ? null : _openCamera,
        ),
        if (_cameraDenied || _wrongPhotos >= kSinkPhotoTriesBeforeSkip) ...[
          const SizedBox(height: 6),
          _secondaryButton(_l10n.paSinkSkipPhoto, _startWater),
        ],
      ],
    );
  }

  /// The saved photos, small, so the user knows which angle to shoot from.
  Widget _referenceStrip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final f in _refs)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Container(
              width: 64,
              height: 84,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kAlarmGold.withValues(alpha: 0.45)),
                boxShadow: const [
                  BoxShadow(color: Color(0x66000000), blurRadius: 10),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.file(f, fit: BoxFit.cover, cacheWidth: 200),
              ),
            ),
          ),
      ],
    );
  }

  Widget _waterStep() {
    final giveUp = _dryRounds >=
        waterTriesBeforeDismiss(recognized: _recognized);
    return Column(
      key: const ValueKey('water'),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_recognized) ...[
              _recognizedChip(),
              const SizedBox(width: 8),
            ],
            _stepChip(2),
          ],
        ),
        const SizedBox(height: 18),
        _waterGauge(),
        const SizedBox(height: 20),
        _title(_listening ? _l10n.paSinkListening : _l10n.paSinkGoTitle),
        const SizedBox(height: 8),
        if (_listening) _body(_l10n.paSinkListeningBody),
        if (!_listening) ...[
          if (_notice != null) _noticeBox(_notice!),
          const SizedBox(height: 16),
          if (giveUp)
            _dismissButton()
          else
            _primaryButton(
              icon: Icons.graphic_eq_rounded,
              label: _l10n.paSinkListenAgain,
              onPressed: _startWater,
            ),
          if (giveUp && !_micDenied) ...[
            const SizedBox(height: 6),
            _secondaryButton(_l10n.paSinkListenAgain, _startWater),
          ],
        ],
      ],
    );
  }

  Widget _recognizedChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: kAlarmMint.withValues(alpha: 0.14),
        border: Border.all(color: kAlarmMint.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, color: kAlarmMint, size: 14),
          const SizedBox(width: 4),
          Text(
            _l10n.paSinkRecognized,
            style: GoogleFonts.manrope(
              color: kAlarmMint,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _waterGauge() {
    const size = 170.0;
    const ring = Color(0xFF5FD3F3);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
          ),
          SizedBox(
            width: size - 10,
            height: size - 10,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: _water.progress),
              duration: const Duration(milliseconds: 500),
              builder: (_, v, __) => CircularProgressIndicator(
                value: v,
                strokeWidth: 9,
                strokeCap: StrokeCap.round,
                backgroundColor: Colors.white.withValues(alpha: 0.07),
                valueColor: const AlwaysStoppedAnimation(ring),
              ),
            ),
          ),
          AnimatedScale(
            scale: 1 + 0.18 * _waterLevel,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            child: Icon(
              _listening ? Icons.water_drop_rounded
                  : Icons.water_drop_outlined,
              color: ring.withValues(alpha: _listening ? 0.95 : 0.6),
              size: 56,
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
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF5FD3F3).withValues(alpha: 0.12),
              border: Border.all(
                color: const Color(0xFF5FD3F3).withValues(alpha: 0.55),
              ),
            ),
            child: const Icon(Icons.water_drop_rounded,
                color: Color(0xFF8FE3F8), size: 46),
          ),
          const SizedBox(height: 22),
          Text(
            _l10n.paSinkDoneTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.cinzel(
              color: kAlarmGoldBright,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              shadows: _shadow,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _l10n.paSinkDoneBody,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: kAlarmText.withValues(alpha: 0.85),
              fontSize: 15.5,
              height: 1.45,
              shadows: _shadow,
            ),
          ),
          const Spacer(),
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
}

/// Slow rings spreading from the lower middle of the screen, like drops
/// falling into a basin; [strength] (0–1) sets how bright they are.
class _RipplePainter extends CustomPainter {
  _RipplePainter({required this.t, required this.strength});

  final double t;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.62);
    final maxR = math.max(size.width, size.height) * 0.75;
    for (var i = 0; i < 4; i++) {
      final p = (t + i / 4) % 1;
      final r = maxR * Curves.easeOut.transform(p);
      final alpha = (1 - p) * 0.22 * strength;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 + 2.2 * (1 - p)
        ..color = const Color(0xFF5FD3F3).withValues(alpha: alpha);
      canvas.drawCircle(center, r, paint);
    }
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF5FD3F3).withValues(alpha: 0.10 * strength),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR * 0.5));
    canvas.drawCircle(center, maxR * 0.5, glow);
  }

  @override
  bool shouldRepaint(_RipplePainter old) =>
      old.t != t || old.strength != strength;
}
