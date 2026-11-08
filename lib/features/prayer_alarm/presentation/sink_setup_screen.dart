import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../data/sink_service.dart';
import '../domain/sink_match.dart';
import 'alarm_theme.dart';

/// Photograph your own sink three times (the reference set for the sink
/// alarm), then try a photo and the water sound before relying on it.
///
/// Pops with true when a complete reference set is saved.
class SinkSetupScreen extends StatefulWidget {
  const SinkSetupScreen({super.key, this.service});

  final SinkService? service;

  @override
  State<SinkSetupScreen> createState() => _SinkSetupScreenState();
}

class _PhotoTry {
  const _PhotoTry(this.matched, this.distance, this.limit);
  final bool matched;
  final double distance;
  final double limit;
}

class _SinkSetupScreenState extends State<SinkSetupScreen> {
  late final SinkService _sink = widget.service ?? SinkService.instance;
  final List<File?> _shots = List.filled(kSinkReferenceCount, null);
  bool _saved = false;
  bool _dirty = false;
  bool _busy = false;

  _PhotoTry? _photoTry;
  StreamSubscription<WaterReading>? _waterSub;
  Timer? _waterTimer;
  WaterTracker? _water;
  double _waterLevel = 0;
  String? _tryError;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final refs = await _sink.references();
    if (!mounted || refs.isEmpty) return;
    setState(() {
      for (var i = 0; i < refs.length; i++) {
        _shots[i] = refs[i];
      }
      _saved = true;
    });
  }

  @override
  void dispose() {
    _stopWater();
    super.dispose();
  }

  bool get _complete => _shots.every((f) => f != null);

  String _stamp() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> _take(int i) async {
    if (_busy) return;
    final target = await _sink.scratchFile('${i}_${_stamp()}');
    setState(() => _busy = true);
    try {
      final ok = await _sink.capture(target);
      if (ok && mounted) {
        setState(() {
          _shots[i] = target;
          _dirty = true;
          _photoTry = null;
        });
      }
    } on SinkException catch (e) {
      _showFailure(e.failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_complete || _busy) return;
    setState(() => _busy = true);
    final shots = [for (final f in _shots) f!];
    await _sink.saveReferences(shots);
    final refs = await _sink.references();
    for (final f in refs) {
      await FileImage(f).evict();
    }
    for (final f in shots) {
      if (!refs.any((r) => r.path == f.path)) {
        try {
          await f.delete();
        } catch (_) {}
      }
    }
    if (!mounted) return;
    setState(() {
      for (var i = 0; i < refs.length; i++) {
        _shots[i] = refs[i];
      }
      _saved = true;
      _dirty = false;
      _busy = false;
    });
    if (!await _sink.requestMicrophone() && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        alarmSnackBar(_l10n.paSinkMicDenied),
      );
    }
  }

  Future<void> _tryPhoto() async {
    if (_busy) return;
    _stopWater();
    final target = await _sink.scratchFile('try_${_stamp()}');
    setState(() {
      _busy = true;
      _tryError = null;
    });
    try {
      final ok = await _sink.capture(target);
      if (!ok) return;
      final refs = await _sink.references();
      final distances = await _sink.distances(target, refs);
      final limit = await _sink.matchLimit();
      if (!mounted || distances.isEmpty) return;
      final best = distances.reduce((a, b) => a < b ? a : b);
      setState(() {
        _photoTry = _PhotoTry(isSinkMatch(distances, limit), best, limit);
      });
    } on SinkException catch (e) {
      _showFailure(e.failure);
    } finally {
      try {
        if (await target.exists()) await target.delete();
      } catch (_) {}
      if (mounted) setState(() => _busy = false);
    }
  }

  void _tryWater() {
    if (_waterSub != null) {
      _stopWater();
      setState(() {});
      return;
    }
    setState(() {
      _water = WaterTracker();
      _waterLevel = 0;
      _tryError = null;
    });
    _waterSub = _sink.water().listen(
      (r) {
        final done = _water!.add(r.water, DateTime.now());
        setState(() => _waterLevel = r.water);
        if (done) _stopWater();
      },
      onError: (Object e) {
        _stopWater();
        if (mounted) {
          setState(() => _tryError = e is SinkException &&
                  e.failure == SinkFailure.micDenied
              ? _l10n.paSinkMicDenied
              : null);
        }
      },
    );
    _waterTimer = Timer(const Duration(seconds: 12), () {
      _stopWater();
      if (mounted) setState(() {});
    });
  }

  void _stopWater() {
    _waterTimer?.cancel();
    _waterTimer = null;
    _waterSub?.cancel();
    _waterSub = null;
  }

  void _showFailure(SinkFailure f) {
    if (!mounted) return;
    final msg = switch (f) {
      SinkFailure.cameraDenied => _l10n.paSinkCameraDenied,
      SinkFailure.micDenied => _l10n.paSinkMicDenied,
      _ => null,
    };
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(alarmSnackBar(msg));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_saved);
      },
      child: AlarmScaffold(
        title: _l10n.paSinkSetupTitle,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _intro(),
            const SizedBox(height: 18),
            AlarmGlassCard(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < kSinkReferenceCount; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _slot(i),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(Icons.lock_outline_rounded,
                            color: kAlarmTextFaint, size: 14),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _l10n.paSinkPrivacy,
                          style: GoogleFonts.manrope(
                            color: kAlarmTextFaint,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _saveButton(),
            if (_saved && !_dirty) ...[
              const SizedBox(height: 22),
              _tryCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _intro() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: kAlarmGold.withValues(alpha: 0.12),
            border: Border.all(color: kAlarmGold.withValues(alpha: 0.40)),
          ),
          child: const Icon(Icons.water_drop_rounded,
              color: kAlarmGold, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            _l10n.paSinkSetupIntro,
            style: GoogleFonts.manrope(
              color: kAlarmTextDim,
              fontSize: 14.5,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  String _shotHint(int i) => switch (i) {
        0 => _l10n.paSinkShot1,
        1 => _l10n.paSinkShot2,
        _ => _l10n.paSinkShot3,
      };

  Widget _slot(int i) {
    final file = _shots[i];
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _busy ? null : () => _take(i),
              borderRadius: BorderRadius.circular(16),
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white.withValues(alpha: 0.04),
                  border: Border.all(
                    color: file != null
                        ? kAlarmGold.withValues(alpha: 0.55)
                        : kAlarmGold.withValues(alpha: 0.22),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (file != null)
                        Image.file(file, fit: BoxFit.cover)
                      else
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.photo_camera_rounded,
                                color: kAlarmGold.withValues(alpha: 0.8),
                                size: 26),
                            const SizedBox(height: 6),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                _l10n.paSinkTapToShoot,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  color: kAlarmTextFaint,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      Positioned(
                        top: 6,
                        left: 6,
                        child: _numberBadge(i + 1, filled: file != null),
                      ),
                      if (file != null)
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withValues(alpha: 0.55),
                            ),
                            child: const Icon(Icons.refresh_rounded,
                                color: kAlarmGoldBright, size: 14),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _shotHint(i),
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: kAlarmTextDim,
            fontSize: 12,
            height: 1.3,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _numberBadge(int n, {required bool filled}) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? kAlarmGold : Colors.black.withValues(alpha: 0.45),
        border: Border.all(color: kAlarmGold.withValues(alpha: 0.7)),
      ),
      child: Text(
        '$n',
        style: GoogleFonts.manrope(
          color: filled ? const Color(0xFF111623) : kAlarmGold,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _saveButton() {
    final enabled = _complete && !_busy && (_dirty || !_saved);
    return FilledButton.icon(
      onPressed: enabled ? _save : null,
      icon: Icon(_saved && !_dirty ? Icons.check_rounded : Icons.save_rounded,
          size: 20),
      label: Text(
        _l10n.paSinkSave,
        style: GoogleFonts.manrope(fontSize: 15.5, fontWeight: FontWeight.w700),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: kAlarmGold,
        foregroundColor: const Color(0xFF111623),
        disabledBackgroundColor: kAlarmGold.withValues(alpha: 0.18),
        disabledForegroundColor: kAlarmTextFaint,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _tryCard() {
    final listening = _waterSub != null;
    return AlarmGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _l10n.paSinkTryTitle,
            style: GoogleFonts.manrope(
              color: kAlarmGold,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _tryButton(
                  icon: Icons.photo_camera_rounded,
                  label: _l10n.paSinkTryPhoto,
                  onTap: _busy ? null : _tryPhoto,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _tryButton(
                  icon: listening
                      ? Icons.stop_rounded
                      : Icons.graphic_eq_rounded,
                  label: _l10n.paSinkTryWater,
                  onTap: _busy ? null : _tryWater,
                  active: listening,
                ),
              ),
            ],
          ),
          if (_photoTry != null) ...[
            const SizedBox(height: 14),
            _photoResult(_photoTry!),
          ],
          if (_water != null) ...[
            const SizedBox(height: 14),
            _waterResult(),
          ],
          if (_tryError != null) ...[
            const SizedBox(height: 12),
            Text(
              _tryError!,
              style: GoogleFonts.manrope(
                color: const Color(0xFFFFC66D),
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tryButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    bool active = false,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: kAlarmGoldBright,
        backgroundColor:
            active ? kAlarmGold.withValues(alpha: 0.12) : Colors.transparent,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        side: BorderSide(color: kAlarmGold.withValues(alpha: 0.45)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _photoResult(_PhotoTry t) {
    final color = t.matched ? kAlarmMint : const Color(0xFFFFA45C);
    return Row(
      children: [
        Icon(t.matched ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.matched ? _l10n.paSinkTryMatch : _l10n.paSinkTryNoMatch,
                style: GoogleFonts.manrope(
                  color: kAlarmText,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _l10n.paSinkScore(
                  t.distance.toStringAsFixed(2),
                  t.limit.toStringAsFixed(2),
                ),
                style: GoogleFonts.manrope(
                  color: kAlarmTextFaint,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _waterResult() {
    final w = _water!;
    final done = w.isDone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.water_drop_outlined,
              color: done ? kAlarmMint : kAlarmGold,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _l10n.paSinkWaterLevel((_waterLevel * 100).round()),
                style: GoogleFonts.manrope(
                  color: kAlarmText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: w.progress,
            minHeight: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation(
              done ? kAlarmMint : kAlarmGold,
            ),
          ),
        ),
      ],
    );
  }
}
