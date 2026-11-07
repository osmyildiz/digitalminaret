import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/enums/prayer_type.dart';
import '../../../core/time/date_time_provider.dart';
import '../../../data/services/adhan_service.dart';
import '../../../data/services/notification_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../presentation/providers/location_provider.dart';
import '../../../presentation/providers/settings_provider.dart';
import '../application/alarm_scheduler.dart';
import '../application/alarm_times_resolver.dart';
import '../data/alarm_kit_service.dart';
import '../data/alarm_repository.dart';
import '../domain/alarm_config.dart';
import '../domain/alarm_sounds.dart';
import '../domain/night_window.dart';
import '../domain/prayer_time_alarm_config.dart';
import 'alarm_theme.dart';
import 'how_it_works_screen.dart';
import 'walk_test_screen.dart';

/// Setup screen for both alarms (SPEC §2, §3), restyled to the app's premium
/// night aesthetic.
///
/// Tahajjud offers two presets — last third & last sixth of the night — plus a
/// custom time (midnight was dropped as too early for most sleepers). Real
/// clock times are resolved against the supplied [nightWindow] (the module
/// never recomputes prayer times). All copy is localized.
class AlarmSetupScreen extends StatefulWidget {
  const AlarmSetupScreen({
    super.key,
    required this.nightWindow,
    required this.repository,
  });

  final NightWindow nightWindow;
  final AlarmRepository repository;

  @override
  State<AlarmSetupScreen> createState() => _AlarmSetupScreenState();
}

class _AlarmSetupScreenState extends State<AlarmSetupScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context)!;
  DateFormat get _hm =>
      DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());

  AlarmConfig _tahajjud = const AlarmConfig(
    kind: AlarmKind.tahajjud,
    enabled: true,
    tahajjudPreset: TahajjudPreset.lastThird,
  );
  AlarmConfig _sabah = const AlarmConfig(
    kind: AlarmKind.sabah,
    enabled: true,
    sabahBeforeShuruq: Duration(minutes: 30),
  );
  PrayerTimeAlarmConfig _prayerTimes = const PrayerTimeAlarmConfig();
  AlarmSound _sound = alarmSoundById(null);
  bool _loaded = false;
  final AlarmKitService _alarmKit = AlarmKitService();

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final t = await widget.repository.getTahajjud();
    final s = await widget.repository.getSabah();
    final pt = await widget.repository.getPrayerTimes();
    final sound = await widget.repository.getSound();
    if (!mounted) return;
    setState(() {
      if (t != null) _tahajjud = t;
      if (s != null) _sabah = s;
      if (pt != null) _prayerTimes = pt;
      _sound = sound;
      _loaded = true;
    });
  }

  Future<void> _save() async {
    // Capture context-bound objects before any await (lint-safe).
    final l10n = _l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final location = context.read<LocationProvider>().location;
    final settings = context.read<SettingsProvider>().settings;

    await widget.repository.saveTahajjud(_tahajjud);
    await widget.repository.saveSabah(_sabah);
    await widget.repository.savePrayerTimes(_prayerTimes);
    await widget.repository.saveSound(_sound.id);
    final alarmKitState = await _requestAlarmPermissions();

    // Schedule immediately rather than waiting for the next app resume.
    if (location != null) {
      try {
        final scheduler = AlarmScheduler(
          plugin: NotificationService().plugin,
          dateTimeProvider: const SystemDateTimeProvider(),
          alarmKit: _alarmKit,
        );
        final resolver = AlarmTimesResolver(
          adhanService: AdhanService(),
          latitude: location.latitude,
          longitude: location.longitude,
          method: settings.calculationMethod,
          madhab: settings.madhab,
          highLatitudeRule: settings.highLatitudeRule,
          adjustments: settings.prayerAdjustments,
        );
        await scheduler.reschedule(
          tahajjud: _tahajjud,
          sabah: _sabah,
          timesFor: resolver.timesFor,
          sound: _sound,
          l10n: l10n,
          prayerTimes: _prayerTimes,
          allTimesFor: resolver.allTimesFor,
        );
      } catch (error) {
        debugPrint('[Alarm] save-time reschedule failed: $error');
      }
    }

    // Saved either way; with AlarmKit refused the alarms still fire as
    // notifications but can't ring through Silent mode — say how to fix it.
    messenger.showSnackBar(alarmSnackBar(
      alarmKitState == 'denied' ? l10n.paAlarmKitDenied : l10n.paSaved,
    ));
    navigator.maybePop();
  }

  /// Best-effort runtime permissions needed for the alarm to actually fire and
  /// be dismissable by walking. Never blocks saving. Returns the AlarmKit
  /// authorization ('unsupported' on Android / iOS < 26).
  Future<String> _requestAlarmPermissions() async {
    var alarmKitState = 'unsupported';
    try {
      // iOS 26+: one-time consent for system alarms (ring through Silent and
      // Focus). Asked first so the system sheet isn't stacked on another.
      alarmKitState = await _alarmKit.requestAuthorization();
      await Permission.notification.request();
      // Android 14+: exact-alarm (so it fires on time) + full-screen-intent
      // (so the ring screen opens over the lock screen) — both denied by
      // default and routed via the FLN plugin.
      await NotificationService().requestAlarmPlatformPermissions();
      // Walk-to-dismiss uses the raw accelerometer (gravity-deviation), which
      // needs NO motion permission on either platform — nothing else to ask.
    } catch (error) {
      debugPrint('[Alarm] permission request skipped: $error');
    }
    return alarmKitState;
  }

  String _fmt(DateTime? t) => t == null ? '—' : _hm.format(t);

  String _presetTitle(TahajjudPreset p) => switch (p) {
        TahajjudPreset.lastThird => _l10n.paPresetLastThird,
        TahajjudPreset.lastSixth => _l10n.paPresetLastSixth,
        _ => '',
      };

  String? _presetSubtitle(TahajjudPreset p) => switch (p) {
        TahajjudPreset.lastThird => _l10n.paPresetLastThirdSubtitle,
        TahajjudPreset.lastSixth => _l10n.paPresetLastSixthSubtitle,
        _ => null,
      };

  String _badgeLabel(TahajjudBadge b) =>
      b == TahajjudBadge.mostVirtuous ? _l10n.paBadgeMostVirtuous : '';

  @override
  Widget build(BuildContext context) {
    return AlarmScaffold(
      title: _l10n.paTitle,
      actions: [
        IconButton(
          tooltip: _l10n.paHowItWorks,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const HowItWorksScreen()),
          ),
          icon: const Icon(Icons.help_outline_rounded, color: kAlarmGold),
        ),
      ],
      child: _loaded
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _tahajjudCard(),
                const SizedBox(height: 18),
                _sabahCard(),
                const SizedBox(height: 18),
                _prayerTimesCard(),
                const SizedBox(height: 18),
                _soundCard(),
                const SizedBox(height: 18),
                _demoCard(),
                const SizedBox(height: 24),
                _saveButton(),
                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const WalkTestScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.directions_walk_rounded,
                        color: kAlarmTextFaint, size: 18),
                    label: Text(
                      'Walk (test)',
                      style: GoogleFonts.manrope(
                        color: kAlarmTextFaint,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(color: kAlarmGold),
            ),
    );
  }

  // --- Tahajjud (§2) -------------------------------------------------------

  Widget _tahajjudCard() {
    final window = widget.nightWindow;
    return AlarmGlassCard(
      glow: _tahajjud.enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            icon: FlutterIslamicIcons.solidCrescentMoon,
            title: _l10n.paTahajjudAlarm,
            enabled: _tahajjud.enabled,
            onToggle: (v) =>
                setState(() => _tahajjud = _tahajjud.copyWith(enabled: v)),
          ),
          if (_tahajjud.enabled) ...[
            const SizedBox(height: 6),
            for (final info in kTahajjudPresets)
              _presetTile(
                selected: _tahajjud.tahajjudPreset == info.preset,
                onTap: () => setState(() =>
                    _tahajjud = _tahajjud.copyWith(tahajjudPreset: info.preset)),
                title: _presetTitle(info.preset),
                subtitle: _presetSubtitle(info.preset),
                badge: _badgeLabel(info.badge),
                time: _fmt(info.resolve(window)),
              ),
            _presetTile(
              selected: _tahajjud.tahajjudPreset == TahajjudPreset.custom,
              onTap: _pickTahajjudCustom,
              title: _l10n.paCustomTime,
              subtitle: _l10n.paRangeBetween(
                _fmt(window.tahajjudCustomEarliest),
                _fmt(window.tahajjudCustomLatest),
              ),
              time: _tahajjud.tahajjudPreset == TahajjudPreset.custom
                  ? _fmt(_tahajjud.customTime)
                  : _l10n.paSelect,
              isAction: true,
            ),
            _daySelector(
              days: _tahajjud.days,
              onChanged: (d) =>
                  setState(() => _tahajjud = _tahajjud.copyWith(days: d)),
            ),
            _walkToggle(
              value: _tahajjud.requireWalk,
              onChanged: (v) => setState(
                () => _tahajjud = _tahajjud.copyWith(requireWalk: v),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickTahajjudCustom() async {
    final window = widget.nightWindow;
    if (!window.hasTahajjudCustomWindow) {
      _toast(_l10n.paTooShortTahajjud);
      return;
    }
    final base = _tahajjud.customTime ?? window.tahajjudCustomEarliest;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
      builder: _pickerTheme,
    );
    if (picked == null || !mounted) return;
    final candidate = _composeNightInstant(picked);
    final clamped = window.clampTahajjudCustom(candidate);
    if (clamped == null) return;
    setState(() {
      _tahajjud = _tahajjud.copyWith(
        tahajjudPreset: TahajjudPreset.custom,
        customTime: clamped,
      );
    });
    if (clamped != candidate) {
      _toast(_l10n.paClampedNotice(_fmt(clamped)));
    }
  }

  // --- Sabah (§3) ----------------------------------------------------------

  Widget _sabahCard() {
    final window = widget.nightWindow;
    return AlarmGlassCard(
      glow: _sabah.enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            icon: Icons.wb_twilight_rounded,
            title: _l10n.paSabahAlarm,
            enabled: _sabah.enabled,
            onToggle: (v) =>
                setState(() => _sabah = _sabah.copyWith(enabled: v)),
          ),
          if (_sabah.enabled) ...[
            const SizedBox(height: 2),
            Text(
              _l10n.paSabahWindowInfo(
                _fmt(window.shuruq),
                _fmt(window.sabahLatest),
              ),
              style: GoogleFonts.manrope(color: kAlarmTextFaint, fontSize: 12.5),
            ),
            const SizedBox(height: 8),
            for (final preset in kSabahPresets)
              _presetTile(
                selected: _sabah.sabahBeforeShuruq == preset,
                onTap: () => setState(() => _sabah = AlarmConfig(
                      kind: AlarmKind.sabah,
                      enabled: _sabah.enabled,
                      sabahBeforeShuruq: preset,
                      requiredSteps: _sabah.requiredSteps,
                      days: _sabah.days,
                      requireWalk: _sabah.requireWalk,
                    )),
                title: _l10n.paMinutesBeforeSunrise(preset.inMinutes),
                time: _fmt(window.sabahPresetTime(preset)),
              ),
            _presetTile(
              selected:
                  _sabah.sabahBeforeShuruq == null && _sabah.customTime != null,
              onTap: _pickSabahCustom,
              title: _l10n.paCustomTime,
              subtitle: _l10n.paRangeBetween(
                _fmt(window.sabahCustomEarliest),
                _fmt(window.sabahLatest),
              ),
              time: _sabah.sabahBeforeShuruq == null &&
                      _sabah.customTime != null
                  ? _fmt(_sabah.customTime)
                  : _l10n.paSelect,
              isAction: true,
            ),
            _daySelector(
              days: _sabah.days,
              onChanged: (d) =>
                  setState(() => _sabah = _sabah.copyWith(days: d)),
            ),
            _walkToggle(
              value: _sabah.requireWalk,
              onChanged: (v) =>
                  setState(() => _sabah = _sabah.copyWith(requireWalk: v)),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickSabahCustom() async {
    final window = widget.nightWindow;
    if (!window.hasSabahWindow) {
      _toast(_l10n.paTooShortSabah);
      return;
    }
    final base = _sabah.customTime ?? window.sabahCustomEarliest;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
      builder: _pickerTheme,
    );
    if (picked == null || !mounted) return;
    final candidate = _composeNightInstant(picked);
    final clamped = window.clampSabahCustom(candidate);
    if (clamped == null) return;
    setState(() {
      _sabah = AlarmConfig(
        kind: AlarmKind.sabah,
        enabled: _sabah.enabled,
        customTime: clamped,
        requiredSteps: _sabah.requiredSteps,
        days: _sabah.days,
        requireWalk: _sabah.requireWalk,
      );
    });
    if (clamped != candidate) {
      _toast(_l10n.paClampedNotice(_fmt(clamped)));
    }
  }

  /// Map a wall-clock [TimeOfDay] onto the right calendar day of the night
  /// window (evening side → Maghrib's date, after-midnight → next day) so the
  /// cross-midnight clamp works (SPEC §10).
  DateTime _composeNightInstant(TimeOfDay tod) {
    final maghrib = widget.nightWindow.maghrib;
    final fajrDate = widget.nightWindow.fajrNext;
    final isEveningSide = tod.hour >= maghrib.hour;
    final date = isEveningSide ? maghrib : fajrDate;
    return DateTime(date.year, date.month, date.day, tod.hour, tod.minute);
  }

  // --- Prayer-time alarms (optional) --------------------------------------

  Widget _prayerTimesCard() {
    return AlarmGlassCard(
      glow: _prayerTimes.enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            icon: Icons.access_alarm_rounded,
            title: _l10n.paPrayerTimesAlarm,
            enabled: _prayerTimes.enabled,
            onToggle: (v) => setState(() {
              // First switch-on with nothing picked → all five, so the toggle
              // does something visible right away.
              _prayerTimes = _prayerTimes.copyWith(
                enabled: v,
                prayers: v && _prayerTimes.prayers.isEmpty
                    ? kAlarmablePrayers.toSet()
                    : null,
              );
            }),
          ),
          const SizedBox(height: 2),
          Text(
            _l10n.paPrayerTimesAlarmSubtitle,
            style: GoogleFonts.manrope(color: kAlarmTextFaint, fontSize: 12.5),
          ),
          if (_prayerTimes.enabled) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final prayer in kAlarmablePrayers)
                  _pillChip(
                    label: AlarmScheduler.prayerDisplayName(prayer, _l10n),
                    selected: _prayerTimes.prayers.contains(prayer),
                    onTap: () => setState(() {
                      final next = <PrayerType>{..._prayerTimes.prayers};
                      if (!next.remove(prayer)) next.add(prayer);
                      _prayerTimes = _prayerTimes.copyWith(prayers: next);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _l10n.paPrayerAlarmLead,
              style: GoogleFonts.manrope(
                color: kAlarmTextDim,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in kPrayerAlarmLeadMinutes)
                  _pillChip(
                    label: m == 0
                        ? _l10n.paPrayerAlarmOnTime
                        : _l10n.paPrayerAlarmMinutesBefore(m),
                    selected: _prayerTimes.minutesBefore == m,
                    onTap: () => setState(() => _prayerTimes =
                        _prayerTimes.copyWith(minutesBefore: m)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _pillChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected
              ? kAlarmGold.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.03),
          border: Border.all(
            color: selected
                ? kAlarmGold.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.manrope(
            color: selected ? kAlarmGold : kAlarmTextFaint,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // --- Alarm sound ---------------------------------------------------------

  Widget _soundCard() {
    return AlarmGlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: _openSoundPicker,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Icon(Icons.music_note_rounded, color: kAlarmGold, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _l10n.paAlarmSound,
                      style: GoogleFonts.cinzel(
                        color: kAlarmGoldBright,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _sound.label,
                      style: GoogleFonts.manrope(
                        color: kAlarmTextDim,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0x66FFD98F)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSoundPicker() async {
    final preview = AudioPlayer();
    var current = _sound;
    final picked = await showModalBottomSheet<AlarmSound>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) {
          Future<void> play(AlarmSound s) async {
            setSheet(() => current = s);
            try {
              await preview.setAsset(s.assetPath);
              await preview.setLoopMode(LoopMode.off);
              await preview.seek(Duration.zero);
              await preview.play();
            } catch (_) {}
          }

          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0E1B30), Color(0xFF060A14)],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: kAlarmGold.withValues(alpha: 0.25)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kAlarmGold.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _l10n.paAlarmSound,
                    style: GoogleFonts.cinzel(
                      color: kAlarmGoldBright,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final s in kAlarmSounds)
                  _soundOption(
                    s,
                    selected: current.id == s.id,
                    onTap: () => play(s),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(current),
                    style: FilledButton.styleFrom(
                      backgroundColor: kAlarmGold,
                      foregroundColor: const Color(0xFF06101F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _l10n.paSelect,
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    await preview.stop();
    await preview.dispose();
    if (picked != null && mounted) {
      setState(() => _sound = picked);
      await widget.repository.saveSound(picked.id);
    }
  }

  Widget _soundOption(
    AlarmSound s, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? kAlarmGold.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? kAlarmGold.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? kAlarmGold : const Color(0x66D2DAF3),
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  s.label,
                  style: GoogleFonts.manrope(
                    color: kAlarmText,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.play_circle_outline_rounded,
                  color: kAlarmGold.withValues(alpha: 0.8), size: 24),
            ],
          ),
        ),
      ),
    );
  }

  // --- Demo / test alarm ---------------------------------------------------

  Widget _demoCard() {
    return AlarmGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: kAlarmGold, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _l10n.paDemoTitle,
                  style: GoogleFonts.cinzel(
                    color: kAlarmGoldBright,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _l10n.paDemoSubtitle,
            style: GoogleFonts.manrope(
              color: kAlarmTextDim,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _demoButton(
                  _l10n.paDemoIn10s,
                  const Duration(seconds: 10),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _demoButton(
                  _l10n.paDemoIn1m,
                  const Duration(minutes: 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _demoButton(String label, Duration after) {
    return OutlinedButton(
      onPressed: () => _scheduleDemo(after),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 13),
        side: BorderSide(color: kAlarmGold.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.manrope(
          color: kAlarmGold,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _scheduleDemo(Duration after) async {
    final l10n = _l10n;
    final messenger = ScaffoldMessenger.of(context);
    await _requestAlarmPermissions();
    try {
      final scheduler = AlarmScheduler(
        plugin: NotificationService().plugin,
        dateTimeProvider: const SystemDateTimeProvider(),
        alarmKit: _alarmKit,
      );
      await scheduler.scheduleTest(
        after: after,
        kind: AlarmKind.tahajjud,
        requireWalk: _tahajjud.requireWalk,
        requiredSteps: _tahajjud.effectiveRequiredSteps,
        sound: _sound,
        l10n: l10n,
      );
      messenger.showSnackBar(alarmSnackBar(l10n.paDemoScheduled));
    } catch (error) {
      debugPrint('[Alarm] demo schedule failed: $error');
    }
  }

  // --- shared bits ---------------------------------------------------------

  Widget _cardHeader({
    required IconData icon,
    required String title,
    required bool enabled,
    required ValueChanged<bool> onToggle,
  }) {
    return Row(
      children: [
        Icon(icon, color: kAlarmGold, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.cinzel(
              color: kAlarmGoldBright,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Switch(
          value: enabled,
          onChanged: onToggle,
          activeThumbColor: const Color(0xFF030612),
          activeTrackColor: kAlarmGold,
          inactiveThumbColor: Colors.white70,
          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
        ),
      ],
    );
  }

  /// Mon–Sun toggle chips. The fire day is the morning you wake (SPEC: pick
  /// which days you'll get up). Shows "Every day" when all are selected.
  Widget _daySelector({
    required Set<int> days,
    required ValueChanged<Set<int>> onChanged,
  }) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dayFmt = DateFormat.E(locale);
    return Padding(
      padding: const EdgeInsets.only(top: 14, left: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _l10n.paRepeat,
                style: GoogleFonts.manrope(
                  color: kAlarmTextDim,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              if (days.length == 7)
                Text(
                  _l10n.paEveryDay,
                  style: GoogleFonts.manrope(
                    color: kAlarmGold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var w = 1; w <= 7; w++)
                _dayChip(
                  // Localized one-letter-ish label (Mon=2026-01-05).
                  label: dayFmt.format(DateTime(2026, 1, 4 + w)),
                  selected: days.contains(w),
                  onTap: () {
                    final next = {...days};
                    if (!next.remove(w)) next.add(w);
                    onChanged(next);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected
              ? kAlarmGold.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.03),
          border: Border.all(
            color: selected
                ? kAlarmGold.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: GoogleFonts.manrope(
            color: selected ? kAlarmGold : kAlarmTextFaint,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  /// Per-alarm toggle: require walking to dismiss, or a plain tap alarm.
  Widget _walkToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          const Icon(Icons.directions_walk_rounded, color: kAlarmGold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _l10n.paRequireWalk,
                  style: GoogleFonts.manrope(
                    color: kAlarmText,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _l10n.paRequireWalkSubtitle,
                  style: GoogleFonts.manrope(
                    color: kAlarmTextFaint,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF030612),
            activeTrackColor: kAlarmGold,
            inactiveThumbColor: Colors.white70,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
          ),
        ],
      ),
    );
  }

  Widget _presetTile({
    required bool selected,
    required VoidCallback onTap,
    required String title,
    required String time,
    String? subtitle,
    String badge = '',
    bool isAction = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? kAlarmGold.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? kAlarmGold.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? kAlarmGold : const Color(0x66D2DAF3),
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: GoogleFonts.manrope(
                              color: kAlarmText,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (badge.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          AlarmChip(badge, color: kAlarmMint),
                        ],
                      ],
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          subtitle,
                          style: GoogleFonts.manrope(
                            color: kAlarmTextFaint,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                time,
                style: GoogleFonts.manrope(
                  color: isAction && !selected ? kAlarmTextDim : kAlarmGold,
                  fontSize: isAction && !selected ? 13 : 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saveButton() {
    return SizedBox(
      height: 54,
      child: FilledButton(
        onPressed: _save,
        style: FilledButton.styleFrom(
          backgroundColor: kAlarmGold,
          foregroundColor: const Color(0xFF06101F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          _l10n.paSave,
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  /// Gold-tinted dark theme for the native time picker so it matches.
  Widget _pickerTheme(BuildContext context, Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.dark(
          primary: kAlarmGold,
          onPrimary: Color(0xFF06101F),
          surface: Color(0xFF0E1B30),
          onSurface: kAlarmText,
        ),
      ),
      child: child!,
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(alarmSnackBar(msg));
  }
}
