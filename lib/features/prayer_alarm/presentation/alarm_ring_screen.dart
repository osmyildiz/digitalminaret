import 'dart:async';
import 'dart:math';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/time/date_time_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../application/gait_verifier.dart';
import '../application/snooze_engine.dart';
import '../domain/alarm_config.dart';
import '../domain/dhikr_missions.dart';
import 'dhikr_mission_view.dart';
import 'sink_mission_view.dart';
import '../../../core/dev/store_shot.dart';

/// The full-screen ring UI (SPEC §4, §5, §6).
///
/// Driven entirely by the module's pure logic:
///   - [SnoozeEngine] decides escalation level and snooze outcomes,
///   - [GaitVerifier] tracks continuous walking from a [GaitSource].
///
/// The platform glue that *launches* this screen at the right moment (exact
/// alarm + full-screen intent / critical alert) and supplies a real
/// [GaitSource] (pedometer) is the deferred platform step — see
/// PLATFORM_RISKS.md. This widget works against the abstractions so it
/// compiles and is testable without those packages.
class AlarmRingScreen extends StatefulWidget {
  const AlarmRingScreen({
    super.key,
    required this.kind,
    required this.deadline,
    required this.requiredSteps,
    required this.gaitSource,
    required this.snoozeEngine,
    this.mission = DismissMission.none,
    this.dhikr,
    this.soundAsset = 'assets/audio/alarm_classic.wav',
    this.dateTimeProvider = const SystemDateTimeProvider(),
    required this.onDismissed,
    required this.onSnoozed,
    required this.onHandoff,
    this.onSilenced,
  });

  /// Tahajjud (deadline = Fajr) or Sabah (deadline = Shuruq).
  final AlarmKind kind;
  final DateTime deadline;
  final int requiredSteps;

  /// What stops the alarm: the gait (walking) task, a dhikr count, or a
  /// plain tap-to-dismiss button. The pedometer only starts for walking.
  final DismissMission mission;

  /// The dhikr to ask for; null = pick a random one (not the last one).
  final DhikrMission? dhikr;

  /// The chosen alarm tone asset to loop while ringing.
  final String soundAsset;
  final GaitSource gaitSource;
  final SnoozeEngine snoozeEngine;
  final DateTimeProvider dateTimeProvider;

  /// User completed the gait task — stop the alarm.
  final ValueChanged<AlarmKind> onDismissed;

  /// Snooze granted — caller reschedules at [DateTime].
  final ValueChanged<DateTime> onSnoozed;

  /// Tahajjud night ended; hand control to the Sabah alarm.
  final VoidCallback onHandoff;

  /// The dhikr mission is done: silence the system alarm while the screen
  /// stays up for the completion card ([onDismissed] follows on close).
  final VoidCallback? onSilenced;

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen> {
  late final GaitVerifier _gait =
      GaitVerifier(requiredSteps: widget.requiredSteps);
  StreamSubscription<void>? _stepSub;
  Timer? _tick;
  // Dedicated looping player so the alarm actually "rings" continuously while
  // the screen is up (the notification sound alone is a single ping). Kept
  // separate from the shared AudioService used for adhan playback.
  final AudioPlayer _alarmPlayer = AudioPlayer();
  AppLocalizations get _l10n => AppLocalizations.of(context)!;
  DateFormat get _hm =>
      DateFormat.Hms(Localizations.localeOf(context).toLanguageTag());

  int _snoozeCount = 0;
  EscalationLevel _level = EscalationLevel.normal;
  String? _flash;
  // True when the pedometer can't deliver steps (permission denied / no
  // hardware) — we then offer a manual dismiss so the user is never trapped.
  bool _gaitUnavailable = false;

  bool get _userStanding =>
      _gait.steps > 0 || _dhikrStarted || _sinkStarted;

  Timer? _gaitFallback;

  // True once at least half the steps are counted and the count then
  // stalls: the user did walk (the sensor undercounts), so offer the
  // plain dismiss as well.
  bool _gaitStalled = false;
  Timer? _gaitStall;
  static const Duration _kGaitStallAfter = Duration(seconds: 20);

  // Dhikr mission state.
  static const String _lastDhikrKey = 'prayer_alarm.last_dhikr_id';
  DhikrMission? _dhikr;
  bool _dhikrStarted = false;
  bool _dhikrDone = false;
  bool _ducked = false;
  Timer? _idleTimer;

  // Sink mission state.
  bool _sinkStarted = false;
  bool _sinkQuiet = false;
  bool _sinkDone = false;

  bool get _walkMission => widget.mission == DismissMission.walk;
  bool get _dhikrMission => widget.mission == DismissMission.dhikr;
  bool get _sinkMission => widget.mission == DismissMission.sink;

  @override
  void initState() {
    super.initState();
    if (_dhikrMission) _loadDhikr();
    if (_walkMission) {
      // Gravity-deviation accelerometer source: real-time, needs no permission,
      // so a single subscription is enough.
      _stepSub = widget.gaitSource.steps().listen(
        _onStep,
        onError: (Object _) {
          if (mounted) setState(() => _gaitUnavailable = true);
        },
        cancelOnError: false,
      );
      // If nothing is detected after 30s, reveal manual dismiss (never trap).
      _gaitFallback = Timer(const Duration(seconds: 30), () {
        if (mounted && _gait.steps == 0) {
          setState(() => _gaitUnavailable = true);
        }
      });
    }
    _startAlarmSound();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _recompute());
    _recompute();
  }

  Future<void> _startAlarmSound() async {
    try {
      // Play through the iOS mute/silent switch: the `playback` category is
      // media audio, which the silent switch does NOT mute (unlike
      // notification sounds). So once the ring screen is open the alarm tone
      // sounds even on silent. (It still can't exceed the system media volume,
      // and the *notification* before tap still needs Critical Alerts to
      // pierce silent — that's a separate, Apple-gated path.)
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.duckOthers,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.sonification,
          usage: AndroidAudioUsage.alarm,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      ));
      await session.setActive(true);

      // The chosen alarm tone — not the adhan/dua. Loops until dismissed.
      await _alarmPlayer.setAsset(widget.soundAsset);
      await _alarmPlayer.setLoopMode(LoopMode.one);
      await _alarmPlayer.setVolume(StoreShot.enabled ? 0 : 1);
      await _alarmPlayer.play();
    } catch (_) {
      // Audio is best-effort; the alarm notification still sounds.
    }
  }

  /// Pick a random dhikr that differs from the one asked last time.
  Future<void> _loadDhikr() async {
    if (widget.dhikr != null) {
      _dhikr = widget.dhikr;
      return;
    }
    int? lastId;
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      lastId = prefs.getInt(_lastDhikrKey);
    } catch (_) {}
    final picked = pickDhikr(Random(), lastId: lastId);
    try {
      await prefs?.setInt(_lastDhikrKey, picked.id);
    } catch (_) {}
    if (mounted) setState(() => _dhikr = picked);
  }

  /// While the user is counting, the alarm drops to a murmur so they can
  /// hear themselves; it comes back to full volume after 20 s without a tap
  /// (fell asleep again).
  void _onDhikrTap() {
    _dhikrStarted = true;
    if (!_ducked) {
      _ducked = true;
      _alarmPlayer.setVolume(0.12);
    }
    _idleTimer?.cancel();
    _idleTimer = Timer(const Duration(seconds: 20), () {
      _ducked = false;
      if (!_dhikrDone) _alarmPlayer.setVolume(1);
    });
  }

  void _onDhikrCompleted() {
    _dhikrDone = true;
    _tick?.cancel();
    _idleTimer?.cancel();
    _alarmPlayer.stop();
    widget.onSilenced?.call();
  }

  /// The microphone can't hear the faucet over the alarm, so the alarm
  /// pauses while the sink view listens and comes back when a round ends
  /// without water (the listener has switched the audio session, hence the
  /// full restart).
  void _onSinkQuiet(bool quiet) {
    _sinkQuiet = quiet;
    if (_sinkDone) return;
    if (quiet) {
      _alarmPlayer.pause();
    } else {
      _startAlarmSound();
    }
  }

  void _onSinkCompleted() {
    _sinkDone = true;
    _tick?.cancel();
    _alarmPlayer.stop();
    widget.onSilenced?.call();
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _stepSub?.cancel();
    _gaitFallback?.cancel();
    _gaitStall?.cancel();
    _tick?.cancel();
    _alarmPlayer.stop();
    _alarmPlayer.dispose();
    super.dispose();
  }

  void _onStep(void _) {
    // Sensor is delivering — clear any "unavailable" fallback state.
    if (_gaitUnavailable && mounted) {
      setState(() => _gaitUnavailable = false);
    }
    final verified = _gait.registerStep(widget.dateTimeProvider.now());
    if (verified) {
      _tick?.cancel();
      _gaitStall?.cancel();
      widget.onDismissed(widget.kind);
      return;
    }
    if (!_gaitStalled && _gait.steps * 2 >= widget.requiredSteps) {
      _gaitStall?.cancel();
      _gaitStall = Timer(_kGaitStallAfter, () {
        if (mounted) setState(() => _gaitStalled = true);
      });
    }
    setState(() {});
  }

  void _recompute() {
    final level = widget.snoozeEngine.currentLevel(
      kind: widget.kind,
      deadline: widget.deadline,
      userStanding: _userStanding,
    );
    if (level == EscalationLevel.ended) {
      _tick?.cancel();
      widget.onHandoff();
      return;
    }
    // The camera sheet may interrupt playback; bring the alarm back once it
    // closes (unless the sink view is listening for water).
    if (_sinkMission && !_sinkQuiet && !_sinkDone && !_alarmPlayer.playing) {
      _alarmPlayer.play();
    }
    setState(() => _level = level);
  }

  void _onSnoozePressed() {
    final outcome = widget.snoozeEngine.requestSnooze(
      kind: widget.kind,
      deadline: widget.deadline,
      snoozeCount: _snoozeCount,
    );
    switch (outcome.result) {
      case SnoozeResult.granted:
        _snoozeCount++;
        widget.onSnoozed(outcome.nextFireTime!);
      case SnoozeResult.denied:
        setState(() => _flash = _l10n.paRingSnoozeDenied);
      case SnoozeResult.handoff:
        widget.onHandoff();
    }
  }

  Color get _bg {
    switch (_level) {
      case EscalationLevel.emergency:
        return const Color(0xFF5A0E12);
      case EscalationLevel.lockdown:
        return const Color(0xFF2A1606);
      case EscalationLevel.normal:
      case EscalationLevel.ended:
        return const Color(0xFF071330);
    }
  }

  String get _headline {
    switch (widget.kind) {
      case AlarmKind.tahajjud:
        return _l10n.paRingTahajjudHeadline;
      case AlarmKind.sabah:
        return _l10n.paRingSabahHeadline;
      case AlarmKind.sahur:
        return _l10n.sahurRingHeadline;
    }
  }

  String _subline(Duration remaining) => switch (widget.kind) {
        AlarmKind.tahajjud =>
          _l10n.paRingTimeToFajr(_fmtRemaining(remaining)),
        AlarmKind.sabah => _l10n.paRingTimeToSunrise(_fmtRemaining(remaining)),
        AlarmKind.sahur => _l10n.sahurRingTimeToImsak(_fmtRemaining(remaining)),
      };

  @override
  Widget build(BuildContext context) {
    final now = widget.dateTimeProvider.now();
    final remaining = widget.deadline.difference(now);
    final snoozeAllowed = _level != EscalationLevel.emergency &&
        remaining > SnoozeEngine.kLockdown;
    final emergency = _level == EscalationLevel.emergency;

    if (_dhikrMission) {
      final dhikr = _dhikr;
      if (dhikr == null) return Scaffold(backgroundColor: _bg);
      return DhikrMissionView(
        dhikr: dhikr,
        headline: _headline,
        clock: _hm.format(now),
        subline: _subline(remaining),
        emergency: emergency && !_dhikrDone,
        snoozeLabel: snoozeAllowed
            ? (_snoozeCount >= 3 ? _l10n.paRingSnoozeShort : _l10n.paRingSnooze)
            : _l10n.paRingSnoozeOff,
        onSnooze: snoozeAllowed ? _onSnoozePressed : null,
        flash: _flash,
        now: widget.dateTimeProvider.now,
        onTap: _onDhikrTap,
        onCompleted: _onDhikrCompleted,
        onClose: () => widget.onDismissed(widget.kind),
      );
    }

    if (_sinkMission) {
      return SinkMissionView(
        headline: _headline,
        clock: _hm.format(now),
        subline: _subline(remaining),
        emergency: emergency && !_sinkDone,
        snoozeLabel: snoozeAllowed
            ? (_snoozeCount >= 3 ? _l10n.paRingSnoozeShort : _l10n.paRingSnooze)
            : _l10n.paRingSnoozeOff,
        onSnooze: snoozeAllowed && !_sinkDone ? _onSnoozePressed : null,
        flash: _flash,
        onStarted: () => _sinkStarted = true,
        onQuiet: _onSinkQuiet,
        onCompleted: _onSinkCompleted,
        onClose: () => widget.onDismissed(widget.kind),
      );
    }

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  const SizedBox(height: 24),
                  Text(
                    _headline,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cinzel(
                      color: const Color(0xFFFFE6A8),
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _hm.format(now),
                    style: GoogleFonts.manrope(
                      color: Colors.white,
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _subline(remaining),
                    style: GoogleFonts.manrope(
                      color: const Color(0xB3D2DAF3),
                      fontSize: 16,
                    ),
                  ),
                  if (emergency) ...[
                    const SizedBox(height: 16),
                    Text(
                      _l10n.paRingEmergency,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        color: const Color(0xFFFF6B6B),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
              _walkMission ? _gaitPanel() : _tapDismissPanel(),
              Column(
                children: [
                  if (_flash != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _flash!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFFFC66D),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  OutlinedButton(
                    onPressed: snoozeAllowed ? _onSnoozePressed : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Color(0x66FFE6A8)),
                    ),
                    child: Text(
                      snoozeAllowed
                          ? (_snoozeCount >= 3
                              ? _l10n.paRingSnoozeShort
                              : _l10n.paRingSnooze)
                          : _l10n.paRingSnoozeOff,
                      style: GoogleFonts.manrope(
                        color: const Color(0xFFFFE6A8),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Plain tap-to-dismiss panel for alarms that don't require walking.
  Widget _tapDismissPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.alarm, color: Color(0xFFFFE6A8), size: 48),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: () {
              _tick?.cancel();
              widget.onDismissed(widget.kind);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFFE6A8),
              foregroundColor: const Color(0xFF06101F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              _l10n.paRingDismiss,
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _gaitPanel() {
    const ring = Color(0xFF4EDAA1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Big round step gauge — the count jumps 1, 2, 3 … as you walk and the
        // arc fills toward the target.
        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _gait.progress),
                  duration: const Duration(milliseconds: 300),
                  builder: (_, value, __) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 12,
                    strokeCap: StrokeCap.round,
                    backgroundColor: const Color(0x1AFFFFFF),
                    valueColor: const AlwaysStoppedAnimation<Color>(ring),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.directions_walk_rounded,
                      color: ring, size: 30),
                  const SizedBox(height: 4),
                  Text(
                    '${_gait.steps}',
                    style: GoogleFonts.manrope(
                      color: Colors.white,
                      fontSize: 72,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '/ ${widget.requiredSteps}',
                    style: GoogleFonts.manrope(
                      color: const Color(0x99D2DAF3),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          _l10n.paRingWalkToStop,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _l10n.paRingNotShake,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: const Color(0x80D2DAF3),
            fontSize: 12,
          ),
        ),
        if (_gaitUnavailable || _gaitStalled) ...[
          const SizedBox(height: 16),
          if (_gaitUnavailable) ...[
            Text(
              _l10n.paGaitUnavailable,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: const Color(0xFFFFC66D),
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton(
            onPressed: () {
              _tick?.cancel();
              widget.onDismissed(widget.kind);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              side: const BorderSide(color: Color(0x66FFE6A8)),
            ),
            child: Text(
              _l10n.paRingDismiss,
              style: GoogleFonts.manrope(
                color: const Color(0xFFFFE6A8),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _fmtRemaining(Duration d) {
    if (d.isNegative) return '00:00';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}
