import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/enums/prayer_type.dart';
import '../../../core/time/date_time_provider.dart';
import '../../../core/utils/alarm_launch_bus.dart';
import '../../../data/models/location_model.dart';
import '../../../data/models/settings_model.dart';
import '../../../data/services/adhan_service.dart';
import '../../../data/services/notification_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../presentation/providers/location_provider.dart';
import '../../../presentation/providers/settings_provider.dart';
import '../application/alarm_scheduler.dart';
import '../application/alarm_times_resolver.dart';
import '../data/alarm_kit_service.dart';
import '../data/alarm_repository.dart';
import '../data/sink_service.dart';
import '../domain/alarm_config.dart';
import '../domain/alarm_sounds.dart';
import '../domain/night_window.dart';
import '../domain/prayer_time_alarm_config.dart';
import '../domain/sahur_alarm_config.dart';
import '../../../core/rules/season_rules_service.dart';
import 'alarm_theme.dart';
import 'how_it_works_screen.dart';
import 'method_suggestion_screen.dart';
import 'sink_setup_screen.dart';
import 'walk_test_screen.dart';

/// Everything a deferred save needs from the widget tree, captured while the
/// screen is still mounted so a pending save can flush from [State.dispose].
typedef _SaveContext = ({
  AppLocalizations l10n,
  ScaffoldMessengerState messenger,
  LocationModel? location,
  SettingsModel settings,
});

/// Setup screen for all alarms (SPEC §2, §3), in the app's night aesthetic.
///
/// The main page is a summary: one card per alarm with its real ring time, an
/// on/off switch and a one-line description. Tapping a card (or "Edit") opens
/// a full page with the presets, days and walk toggle. There is no Save
/// button — every change is persisted and the alarms rescheduled shortly
/// after it is made. Real clock times are resolved against the supplied
/// [nightWindow] (the module never recomputes prayer times).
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
  String get _locale => Localizations.localeOf(context).toLanguageTag();
  DateFormat get _hm => DateFormat.Hm(_locale);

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

  /// Bumped on every change so an open edit page rebuilds with this state.
  final ValueNotifier<int> _revision = ValueNotifier(0);
  Timer? _saveTimer;
  _SaveContext? _pendingSave;
  Future<void> _saving = Future.value();
  bool _permissionsAsked = false;

  /// The sink mission needs iOS 17+ with a camera; elsewhere it shows as
  /// "Soon".
  bool _sinkSupported = false;

  @override
  void initState() {
    super.initState();
    _restore();
    SinkService.instance.isSupported().then((ok) {
      if (!mounted || !ok) return;
      setState(() => _sinkSupported = true);
      _revision.value++;
    });
  }

  /// Picking the sink mission the first time asks for the sink photos; the
  /// mission is only set once they are saved.
  Future<void> _pickMission(
    DismissMission m,
    ValueChanged<DismissMission> onChanged,
  ) async {
    if (m == DismissMission.sink &&
        !await SinkService.instance.hasReferences()) {
      if (!mounted) return;
      final saved = await _openSinkSetup();
      if (saved != true) return;
    }
    onChanged(m);
  }

  Future<bool?> _openSinkSetup() => Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const SinkSetupScreen()),
      );

  @override
  void dispose() {
    // Leaving inside the debounce window must not drop the last change.
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      _flushSave();
    }
    _revision.dispose();
    super.dispose();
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

  // --- auto-save -----------------------------------------------------------

  /// Apply a settings change, refresh any open edit page, and save shortly
  /// after. Debounced so tapping through presets reschedules only once.
  void _change(VoidCallback fn) {
    setState(fn);
    _revision.value++;
    _pendingSave = (
      l10n: _l10n,
      messenger: ScaffoldMessenger.of(context),
      location: context.read<LocationProvider>().location,
      settings: context.read<SettingsProvider>().settings,
    );
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _flushSave);
  }

  void _flushSave() {
    final ctx = _pendingSave;
    if (ctx == null) return;
    _pendingSave = null;
    // Snapshot now, and chain so two reschedules never interleave.
    final tahajjud = _tahajjud;
    final sabah = _sabah;
    final prayerTimes = _prayerTimes;
    final sound = _sound;
    _saving = _saving.then(
      (_) => _persist(ctx, tahajjud, sabah, prayerTimes, sound),
    );
  }

  Future<void> _persist(
    _SaveContext ctx,
    AlarmConfig tahajjud,
    AlarmConfig sabah,
    PrayerTimeAlarmConfig prayerTimes,
    AlarmSound sound,
  ) async {
    final repository = widget.repository;
    try {
      await repository.saveTahajjud(tahajjud);
      await repository.saveSabah(sabah);
      await repository.savePrayerTimes(prayerTimes);
      await repository.saveSound(sound.id);
      if (!_permissionsAsked) {
        // Once per visit: asked on the first change rather than on open, so
        // the system sheet appears when the user is setting an alarm.
        _permissionsAsked = true;
        final alarmKitState = await _requestAlarmPermissions();
        // Saved either way; with AlarmKit refused the alarms still fire as
        // notifications but can't ring through Silent mode — say how to fix.
        if (alarmKitState == 'denied') {
          ctx.messenger.showSnackBar(alarmSnackBar(ctx.l10n.paAlarmKitDenied));
        }
      }
      final location = ctx.location;
      if (location == null) return;
      final settings = ctx.settings;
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
        tahajjud: tahajjud,
        sabah: sabah,
        timesFor: resolver.timesFor,
        sound: sound,
        l10n: ctx.l10n,
        prayerTimes: prayerTimes,
        allTimesFor: resolver.allTimesFor,
        // Set on the imsakiye screen; carried through so this reschedule
        // doesn't drop it.
        sahur: await repository.getSahur() ?? const SahurAlarmConfig(),
        isRamadan: const DefaultSeasonRulesService().isRamadan,
      );
    } catch (error) {
      debugPrint('[Alarm] auto-save failed: $error');
    }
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

  // --- labels --------------------------------------------------------------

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

  /// Localized short weekday name (Mon=1 … Sun=7; 2026-01-05 is a Monday).
  String _weekday(int w) =>
      DateFormat.E(_locale).format(DateTime(2026, 1, 4 + w));

  String _daysLabel(Set<int> days) {
    if (days.length == 7) return _l10n.paEveryDay;
    if (days.isEmpty) return '—';
    return [
      for (var w = 1; w <= 7; w++)
        if (days.contains(w)) _weekday(w),
    ].join(' ');
  }

  /// When each alarm would ring tonight, shown even while it is switched off.
  DateTime? get _tahajjudTime =>
      _tahajjud.copyWith(enabled: true).resolveFireTime(widget.nightWindow);
  DateTime? get _sabahTime =>
      _sabah.copyWith(enabled: true).resolveFireTime(widget.nightWindow);

  String get _tahajjudChoice {
    final preset = _tahajjud.tahajjudPreset;
    if (preset == null) return '';
    final lead = tahajjudLeadBeforeFajr(preset);
    if (lead != null) return _l10n.paMinutesBeforeFajr(lead.inMinutes);
    if (preset == TahajjudPreset.custom) return _l10n.paCustomTime;
    return _presetTitle(preset);
  }

  String get _sabahChoice {
    final before = _sabah.sabahBeforeShuruq;
    return before == null
        ? _l10n.paCustomTime
        : _l10n.paMinutesBeforeSunrise(before.inMinutes);
  }

  String get _tahajjudReference =>
      _l10n.paTahajjudFajrInfo(_fmt(widget.nightWindow.fajrNext));

  String get _sabahReference => _l10n.paSabahWindowInfo(
        _fmt(widget.nightWindow.shuruq),
        _fmt(widget.nightWindow.sabahLatest),
      );

  String get _prayerLeadLabel => _prayerTimes.minutesBefore == 0
      ? _l10n.paPrayerAlarmOnTime
      : _l10n.paPrayerAlarmMinutesBefore(_prayerTimes.minutesBefore);

  // --- toggles (shared by the summary cards and the edit pages) -----------

  void _toggleTahajjud(bool v) =>
      _change(() => _tahajjud = _tahajjud.copyWith(enabled: v));

  void _toggleSabah(bool v) =>
      _change(() => _sabah = _sabah.copyWith(enabled: v));

  void _togglePrayerTimes(bool v) => _change(() {
        // First switch-on with nothing picked → all five, so the toggle does
        // something visible right away.
        _prayerTimes = _prayerTimes.copyWith(
          enabled: v,
          prayers: v && _prayerTimes.prayers.isEmpty
              ? kAlarmablePrayers.toSet()
              : null,
        );
      });

  // --- main page -----------------------------------------------------------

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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _summaryCard(
                  icon: FlutterIslamicIcons.solidCrescentMoon,
                  title: _l10n.paTahajjudAlarm,
                  enabled: _tahajjud.enabled,
                  onToggle: _toggleTahajjud,
                  headline: _bigTime(_tahajjudTime, _tahajjud.enabled),
                  detail: '$_tahajjudChoice · ${_daysLabel(_tahajjud.days)}',
                  mission: _tahajjud.mission,
                  footer: _tahajjudReference,
                  onEdit: _openTahajjudEditor,
                ),
                const SizedBox(height: 14),
                _summaryCard(
                  icon: Icons.wb_twilight_rounded,
                  title: _l10n.paSabahAlarm,
                  enabled: _sabah.enabled,
                  onToggle: _toggleSabah,
                  headline: _bigTime(_sabahTime, _sabah.enabled),
                  detail: '$_sabahChoice · ${_daysLabel(_sabah.days)}',
                  mission: _sabah.mission,
                  footer: _sabahReference,
                  onEdit: _openSabahEditor,
                ),
                const SizedBox(height: 14),
                _summaryCard(
                  icon: Icons.access_alarm_rounded,
                  title: _l10n.paPrayerTimesAlarm,
                  enabled: _prayerTimes.enabled,
                  onToggle: _togglePrayerTimes,
                  headline: _prayerNames(),
                  footer: '${_l10n.paPrayerAlarmLead} · $_prayerLeadLabel',
                  onEdit: _openPrayerTimesEditor,
                ),
                const SizedBox(height: 14),
                _extrasCard(),
                const SizedBox(height: 14),
                _suggestCard(),
                const SizedBox(height: 20),
                _autoSaveNote(),
                if (kDebugMode)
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
                if (kDebugMode)
                  Center(
                    child: TextButton.icon(
                      // Opens the real ring screen through the launch bus,
                      // exactly like a fired dhikr alarm would.
                      onPressed: () {
                        final now = DateTime.now();
                        AlarmLaunchBus.pending.value = PlannedAlarm(
                          id: 9400,
                          kind: AlarmKind.tahajjud,
                          fireTime: now,
                          deadline: now.add(const Duration(minutes: 20)),
                          requiredSteps: 25,
                          mission: DismissMission.dhikr,
                        ).payload;
                      },
                      icon: const Icon(FlutterIslamicIcons.tasbih,
                          color: kAlarmTextFaint, size: 18),
                      label: Text(
                        'Dhikr (test)',
                        style: GoogleFonts.manrope(
                          color: kAlarmTextFaint,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (kDebugMode)
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        final now = DateTime.now();
                        AlarmLaunchBus.pending.value = PlannedAlarm(
                          id: 9401,
                          kind: AlarmKind.tahajjud,
                          fireTime: now,
                          deadline: now.add(const Duration(minutes: 20)),
                          requiredSteps: 25,
                          mission: DismissMission.sink,
                        ).payload;
                      },
                      icon: const Icon(Icons.water_drop_rounded,
                          color: kAlarmTextFaint, size: 18),
                      label: Text(
                        'Sink (test)',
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

  /// One alarm at a glance: title + switch, the ring time, what it is set
  /// to, and a footer with the reference time and the way into its editor.
  Widget _summaryCard({
    required IconData icon,
    required String title,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required Widget headline,
    String? detail,
    DismissMission mission = DismissMission.none,
    required String footer,
    required VoidCallback onEdit,
  }) {
    return AlarmGlassCard(
      glow: enabled,
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cardHeader(
                  icon: icon,
                  title: title,
                  enabled: enabled,
                  onToggle: onToggle,
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: headline,
                ),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(
                            color: enabled ? kAlarmTextDim : kAlarmTextFaint,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (mission != DismissMission.none) ...[
                        const SizedBox(width: 8),
                        Icon(
                          _missionIcon(mission),
                          size: 16,
                          color: enabled ? kAlarmGold : kAlarmTextFaint,
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _hairline(),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        footer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          color: kAlarmTextFaint,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                      child: Row(
                        children: [
                          Text(
                            _l10n.paEdit,
                            style: GoogleFonts.manrope(
                              color: kAlarmGold,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: kAlarmGold,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bigTime(DateTime? time, bool enabled, {double size = 46}) {
    return Text(
      _fmt(time),
      style: GoogleFonts.manrope(
        color: enabled ? kAlarmGoldBright : kAlarmTextFaint,
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w300,
        letterSpacing: 1,
        fontFeatures: const [FontFeature.tabularFigures()],
        shadows: enabled
            ? [
                Shadow(
                  color: kAlarmGold.withValues(alpha: 0.35),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
    );
  }

  Widget _prayerNames() {
    final picked = [
      for (final p in kAlarmablePrayers)
        if (_prayerTimes.prayers.contains(p))
          AlarmScheduler.prayerDisplayName(p, _l10n),
    ];
    final on = _prayerTimes.enabled && picked.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        picked.isEmpty ? _l10n.paNoPrayersPicked : picked.join('  ·  '),
        style: GoogleFonts.manrope(
          color: on ? kAlarmText : kAlarmTextFaint,
          fontSize: 17,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Sound and the test alarm: two quiet settings rows in one card.
  Widget _extrasCard() {
    return AlarmGlassCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            InkWell(
              onTap: _openSoundPicker,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
                child: Row(
                  children: [
                    const Icon(Icons.music_note_rounded,
                        color: kAlarmGold, size: 20),
                    const SizedBox(width: 14),
                    Expanded(child: _rowLabel(_l10n.paAlarmSound)),
                    Text(
                      _sound.label(_l10n),
                      style: GoogleFonts.manrope(
                        color: kAlarmTextDim,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_right_rounded,
                        color: Color(0x66FFD98F)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 52, end: 18),
              child: _hairline(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: kAlarmGold, size: 20),
                  const SizedBox(width: 14),
                  Expanded(child: _rowLabel(_l10n.paDemoTitle)),
                  _demoPill(_l10n.paDemoIn10s, const Duration(seconds: 10)),
                  const SizedBox(width: 8),
                  _demoPill(_l10n.paDemoIn1m, const Duration(minutes: 1)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "Have a way to wake up for prayer?" — opens the suggestion form.
  Widget _suggestCard() {
    return AlarmGlassCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const MethodSuggestionScreen(),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kAlarmGold.withValues(alpha: 0.12),
                    border: Border.all(
                      color: kAlarmGold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Icon(Icons.tips_and_updates_rounded,
                      color: kAlarmGold, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _l10n.paSuggestCardTitle,
                        style: GoogleFonts.manrope(
                          color: kAlarmText,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _l10n.paSuggestCardBody,
                        style: GoogleFonts.manrope(
                          color: kAlarmTextDim,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0x66FFD98F)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowLabel(String text) => Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          color: kAlarmText,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      );

  Widget _demoPill(String label, Duration after) {
    return InkWell(
      onTap: () => _scheduleDemo(after),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kAlarmGold.withValues(alpha: 0.5)),
        ),
        child: Text(
          label,
          style: GoogleFonts.manrope(
            color: kAlarmGold,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _autoSaveNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle_outline_rounded,
            color: kAlarmTextFaint, size: 14),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            _l10n.paAutoSave,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(color: kAlarmTextFaint, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _hairline() =>
      Container(height: 1, color: Colors.white.withValues(alpha: 0.07));

  // --- edit pages ----------------------------------------------------------

  /// Push a full-page editor. It is built from this state and rebuilt on
  /// every [_change], so the summary and the editor never disagree.
  void _openEditor(String title, List<Widget> Function() sections) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AlarmScaffold(
          title: title,
          child: ListenableBuilder(
            listenable: _revision,
            builder: (_, __) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                ...sections(),
                const SizedBox(height: 20),
                _autoSaveNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The top of an editor: what the alarm is anchored to, the switch, and
  /// the resulting ring time, large.
  Widget _editorHero({
    required IconData icon,
    required String reference,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    Widget? headline,
  }) {
    return AlarmGlassCard(
      glow: enabled,
      padding: const EdgeInsets.fromLTRB(18, 10, 8, 18),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: kAlarmGold, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  reference,
                  style: GoogleFonts.manrope(
                    color: kAlarmTextDim,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _goldSwitch(enabled, onToggle),
            ],
          ),
          if (headline != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 10),
              child: headline,
            ),
        ],
      ),
    );
  }

  /// A group of editor options; dimmed (still usable) while the alarm is off.
  Widget _editorSection({
    required bool enabled,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(14, 6, 14, 14),
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled ? 1 : 0.5,
        child: AlarmGlassCard(padding: padding, child: child),
      ),
    );
  }

  void _openTahajjudEditor() {
    _openEditor(_l10n.paTahajjudAlarm, () {
      final window = widget.nightWindow;
      final on = _tahajjud.enabled;
      return [
        _editorHero(
          icon: FlutterIslamicIcons.solidCrescentMoon,
          reference: _tahajjudReference,
          enabled: on,
          onToggle: _toggleTahajjud,
          headline: _bigTime(_tahajjudTime, on, size: 60),
        ),
        _editorSection(
          enabled: on,
          child: Column(
            children: [
              for (final info in kTahajjudPresets)
                _presetTile(
                  selected: _tahajjud.tahajjudPreset == info.preset,
                  onTap: () => _change(() => _tahajjud =
                      _tahajjud.copyWith(tahajjudPreset: info.preset)),
                  title: _presetTitle(info.preset),
                  subtitle: _presetSubtitle(info.preset),
                  badge: _badgeLabel(info.badge),
                  time: _fmt(info.resolve(window)),
                ),
              Row(
                children: [
                  for (final preset in kTahajjudBeforeFajrPresets) ...[
                    if (preset != kTahajjudBeforeFajrPresets.first)
                      const SizedBox(width: 8),
                    Expanded(
                      child: _leadBox(
                        selected: _tahajjud.tahajjudPreset == preset,
                        onTap: () => _change(() => _tahajjud =
                            _tahajjud.copyWith(tahajjudPreset: preset)),
                        title: _l10n.paMinutesBeforeFajr(
                          tahajjudLeadBeforeFajr(preset)!.inMinutes,
                        ),
                        time: _fmt(tahajjudPresetTime(preset, window)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        _editorSection(
          enabled: on,
          padding: const EdgeInsets.fromLTRB(18, 4, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _daySelector(
                  days: _tahajjud.days,
                  onChanged: (d) =>
                      _change(() => _tahajjud = _tahajjud.copyWith(days: d)),
                ),
              ),
              _missionPicker(
                value: _tahajjud.mission,
                onChanged: (m) => _change(
                  () => _tahajjud = _tahajjud.copyWith(mission: m),
                ),
              ),
            ],
          ),
        ),
      ];
    });
  }

  /// A Sabah config at [preset] minutes before sunrise, dropping any custom
  /// time (copyWith can't clear it).
  AlarmConfig _sabahAtPreset(Duration preset) => AlarmConfig(
        kind: AlarmKind.sabah,
        enabled: _sabah.enabled,
        sabahBeforeShuruq: preset,
        requiredSteps: _sabah.requiredSteps,
        days: _sabah.days,
        mission: _sabah.mission,
      );

  void _openSabahEditor() {
    _openEditor(_l10n.paSabahAlarm, () {
      final window = widget.nightWindow;
      final on = _sabah.enabled;
      final isCustom =
          _sabah.sabahBeforeShuruq == null && _sabah.customTime != null;

      Widget presetBox(Duration preset) => _leadBox(
            selected: _sabah.sabahBeforeShuruq == preset,
            onTap: () => _change(() => _sabah = _sabahAtPreset(preset)),
            title: _l10n.paMinutesBeforeSunrise(preset.inMinutes),
            time: _fmt(window.sabahPresetTime(preset)),
          );

      return [
        _editorHero(
          icon: Icons.wb_twilight_rounded,
          reference: _sabahReference,
          enabled: on,
          onToggle: _toggleSabah,
          headline: _bigTime(_sabahTime, on, size: 60),
        ),
        _editorSection(
          enabled: on,
          child: Column(
            children: [
              // The presets as a 2-column grid of boxes.
              for (var i = 0; i < kSabahPresets.length; i += 2)
                Row(
                  children: [
                    Expanded(child: presetBox(kSabahPresets[i])),
                    const SizedBox(width: 8),
                    Expanded(
                      child: i + 1 < kSabahPresets.length
                          ? presetBox(kSabahPresets[i + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              _presetTile(
                selected: isCustom,
                onTap: _pickSabahCustom,
                title: _l10n.paCustomTime,
                subtitle: _l10n.paRangeBetween(
                  _fmt(window.sabahCustomEarliest),
                  _fmt(window.sabahLatest),
                ),
                time: isCustom ? _fmt(_sabah.customTime) : _l10n.paSelect,
                isAction: true,
              ),
            ],
          ),
        ),
        _editorSection(
          enabled: on,
          padding: const EdgeInsets.fromLTRB(18, 4, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _daySelector(
                  days: _sabah.days,
                  onChanged: (d) =>
                      _change(() => _sabah = _sabah.copyWith(days: d)),
                ),
              ),
              _missionPicker(
                value: _sabah.mission,
                onChanged: (m) =>
                    _change(() => _sabah = _sabah.copyWith(mission: m)),
              ),
            ],
          ),
        ),
      ];
    });
  }

  void _openPrayerTimesEditor() {
    _openEditor(_l10n.paPrayerTimesAlarm, () {
      final on = _prayerTimes.enabled;
      return [
        _editorHero(
          icon: Icons.access_alarm_rounded,
          reference: _l10n.paPrayerTimesAlarmSubtitle,
          enabled: on,
          onToggle: _togglePrayerTimes,
        ),
        _editorSection(
          enabled: on,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final prayer in kAlarmablePrayers)
                    _pillChip(
                      label: AlarmScheduler.prayerDisplayName(prayer, _l10n),
                      selected: _prayerTimes.prayers.contains(prayer),
                      onTap: () => _change(() {
                        final next = <PrayerType>{..._prayerTimes.prayers};
                        if (!next.remove(prayer)) next.add(prayer);
                        _prayerTimes = _prayerTimes.copyWith(prayers: next);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              _hairline(),
              const SizedBox(height: 14),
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
                      onTap: () => _change(() => _prayerTimes =
                          _prayerTimes.copyWith(minutesBefore: m)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ];
    });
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
    _change(() {
      _sabah = AlarmConfig(
        kind: AlarmKind.sabah,
        enabled: _sabah.enabled,
        customTime: clamped,
        requiredSteps: _sabah.requiredSteps,
        days: _sabah.days,
        mission: _sabah.mission,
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

  Future<void> _openSoundPicker() async {
    final preview = AudioPlayer();
    // The default (ambient) session is muted by the Silent switch, so the
    // preview stayed silent on most phones; play it like the ring screen.
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.duckOthers,
      ));
    } catch (error) {
      debugPrint('[Alarm] preview audio session failed: $error');
    }
    var current = _sound;
    String? playingId;
    if (!mounted) return;
    final picked = await showModalBottomSheet<AlarmSound>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) {
          // Tap selects and previews; tapping the playing tone again stops it.
          Future<void> play(AlarmSound s) async {
            if (playingId == s.id) {
              setSheet(() => playingId = null);
              await preview.stop();
              return;
            }
            setSheet(() {
              current = s;
              playingId = s.id;
            });
            try {
              await preview.stop();
              await preview.setAsset(s.assetPath);
              await preview.setLoopMode(LoopMode.off);
              await preview.play();
            } catch (error) {
              debugPrint('[Alarm] preview failed: $error');
            }
            if (playingId == s.id && sheetCtx.mounted) {
              setSheet(() => playingId = null);
            }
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
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(sheetCtx).size.height * 0.6,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final s in kAlarmSounds)
                          _soundOption(
                            s,
                            selected: current.id == s.id,
                            playing: playingId == s.id,
                            onTap: () => play(s),
                          ),
                      ],
                    ),
                  ),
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
    if (picked != null && mounted && picked.id != _sound.id) {
      // Scheduled alarms carry the tone, so a new one reschedules them too.
      _change(() => _sound = picked);
    }
  }

  Widget _soundOption(
    AlarmSound s, {
    required bool selected,
    required bool playing,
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
                  s.label(_l10n),
                  style: GoogleFonts.manrope(
                    color: kAlarmText,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                  playing
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline_rounded,
                  color: kAlarmGold.withValues(alpha: 0.8),
                  size: 24),
            ],
          ),
        ),
      ),
    );
  }

  // --- Demo / test alarm ---------------------------------------------------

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
        // The test alarm always rings as a normal alarm; walking is tried
        // from the separate walk test screen.
        mission: DismissMission.none,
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
        _goldSwitch(enabled, onToggle),
      ],
    );
  }

  Widget _goldSwitch(bool value, ValueChanged<bool> onChanged) => Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: const Color(0xFF030612),
        activeTrackColor: kAlarmGold,
        inactiveThumbColor: Colors.white70,
        inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
      );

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
  static IconData _missionIcon(DismissMission m) => switch (m) {
        DismissMission.none => Icons.alarm_rounded,
        DismissMission.walk => Icons.directions_walk_rounded,
        DismissMission.dhikr => FlutterIslamicIcons.tasbih,
        DismissMission.sink => Icons.water_drop_rounded,
      };

  String _missionName(DismissMission m) => switch (m) {
        DismissMission.none => _l10n.paMissionNone,
        DismissMission.walk => _l10n.paMissionWalk,
        DismissMission.dhikr => _l10n.paMissionDhikr,
        DismissMission.sink => _l10n.paMissionSink,
      };

  String _missionDescription(DismissMission m) => switch (m) {
        DismissMission.none => _l10n.paMissionNoneSub,
        DismissMission.walk => _l10n.paRequireWalkSubtitle,
        DismissMission.dhikr => _l10n.paMissionDhikrSub,
        DismissMission.sink => _l10n.paMissionSinkSub,
      };

  /// What the user must do to stop the alarm: four tiles in a row (the
  /// sink mission is locked as "Soon" where the phone can't run it) and a
  /// line saying what the selected one asks for.
  Widget _missionPicker({
    required DismissMission value,
    required ValueChanged<DismissMission> onChanged,
  }) {
    Widget tile(DismissMission m) {
      final selected = m == value;
      final available = m != DismissMission.sink || _sinkSupported;
      final color = !available
          ? kAlarmTextFaint.withValues(alpha: 0.5)
          : selected
              ? kAlarmGold
              : kAlarmTextDim;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: InkWell(
            onTap: available ? () => _pickMission(m, onChanged) : null,
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 10),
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
              child: Column(
                children: [
                  Icon(_missionIcon(m), color: color, size: 22),
                  const SizedBox(height: 6),
                  Text(
                    _missionName(m),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: available ? (selected ? kAlarmText : kAlarmTextDim)
                          : color,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // "Soon" sits as a badge on the tile's top edge, so the unavailable
    // tile keeps the same height as the others.
    Widget slot(DismissMission m) {
      if (m != DismissMission.sink || _sinkSupported) return tile(m);
      return Expanded(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(children: [tile(m)]),
            Positioned(
              top: -7,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A2236),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: kAlarmGold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _l10n.paMissionSoon,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: kAlarmGold.withValues(alpha: 0.75),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16, right: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _l10n.paMissionTitle,
            style: GoogleFonts.manrope(
              color: kAlarmText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final m in DismissMission.values) slot(m)],
          ),
          const SizedBox(height: 8),
          Text(
            _missionDescription(value),
            style: GoogleFonts.manrope(
              color: kAlarmTextFaint,
              fontSize: 12,
              height: 1.3,
            ),
          ),
          if (value == DismissMission.sink)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: TextButton.icon(
                onPressed: _openSinkSetup,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.photo_library_outlined,
                    color: kAlarmGold, size: 16),
                label: Text(
                  _l10n.paSinkChange,
                  style: GoogleFonts.manrope(
                    color: kAlarmGold,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// A half-width preset box: label on top, the real alarm time under it.
  Widget _leadBox({
    required bool selected,
    required VoidCallback onTap,
    required String title,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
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
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: kAlarmText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                time,
                style: GoogleFonts.manrope(
                  color: kAlarmGold,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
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
                    // Wrap, so a long badge drops under the title instead of
                    // squeezing it onto three lines.
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.manrope(
                            color: kAlarmText,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (badge.isNotEmpty)
                          AlarmChip(badge, color: kAlarmMint),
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
