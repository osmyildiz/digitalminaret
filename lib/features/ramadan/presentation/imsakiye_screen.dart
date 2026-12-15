import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/time/date_time_provider.dart';
import '../../../data/models/location_model.dart';
import '../../../data/models/prayer_times_model.dart';
import '../../../data/models/settings_model.dart';
import '../../../data/services/adhan_service.dart';
import '../../../data/services/notification_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../presentation/providers/location_provider.dart';
import '../../../presentation/providers/settings_provider.dart';
import '../../holy_days/domain/holy_days.dart';
import '../../prayer_alarm/application/alarm_scheduler.dart';
import '../../prayer_alarm/application/reschedule_saved_alarms.dart';
import '../../prayer_alarm/data/alarm_kit_service.dart';
import '../../prayer_alarm/data/alarm_repository.dart';
import '../../prayer_alarm/domain/alarm_config.dart';
import '../../prayer_alarm/domain/sahur_alarm_config.dart';
import '../../prayer_alarm/presentation/alarm_theme.dart';
import '../domain/ramadan_calendar.dart';

const _tabular = [FontFeature.tabularFigures()];

/// The Ramadan timetable (imsakiye): today's countdown to imsak or iftar,
/// the sahur alarm, and the whole month's times for the user's location
/// with the app's own method, madhab and minute adjustments. Before
/// Ramadan it shows the coming one.
class ImsakiyeScreen extends StatefulWidget {
  const ImsakiyeScreen({
    super.key,
    this.dateTimeProvider = const SystemDateTimeProvider(),
    AlarmRepository? repository,
  }) : _repository = repository;

  final DateTimeProvider dateTimeProvider;
  final AlarmRepository? _repository;

  @override
  State<ImsakiyeScreen> createState() => _ImsakiyeScreenState();
}

class _ImsakiyeScreenState extends State<ImsakiyeScreen> {
  late final AlarmRepository _repository =
      widget._repository ?? AlarmRepository();
  final _alarmKit = AlarmKitService();
  final _scroll = ScrollController();
  Timer? _tick;
  Timer? _saveTimer;
  Future<void> _saving = Future.value();
  bool _permissionsAsked = false;
  SahurAlarmConfig _sahur = const SahurAlarmConfig();

  // Cached month, rebuilt when location/settings change.
  String? _cacheKey;
  RamadanPeriod? _ramadan;
  List<PrayerTimesModel> _times = const [];

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _repository.getSahur().then((s) {
      if (s != null && mounted) setState(() => _sahur = s);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _saveTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _ensureMonth(LocationModel location, SettingsModel settings) {
    final now = widget.dateTimeProvider.now();
    final key = '${location.latitude},${location.longitude},'
        '${settings.calculationMethod.name},${settings.madhab.name},'
        '${settings.highLatitudeRule.name},${settings.prayerAdjustments},'
        '${now.year}-${now.month}-${now.day}';
    if (key == _cacheKey) return;
    _cacheKey = key;
    final ramadan = currentOrNextRamadan(now);
    final adhan = AdhanService();
    PrayerTimesModel at(DateTime d) => adhan.calculatePrayerTimes(
          latitude: location.latitude,
          longitude: location.longitude,
          date: d,
          method: settings.calculationMethod,
          madhab: settings.madhab,
          highLatitudeRule: settings.highLatitudeRule,
          adjustments: settings.prayerAdjustments,
        );
    _ramadan = ramadan;
    // One extra day so the night after the last iftar still has a "next".
    _times = [
      for (final d in ramadan.days) at(d),
      at(ramadan.last.add(const Duration(days: 1))),
    ];
  }

  static const double _rowHeight = 48;

  // --- sahur alarm -----------------------------------------------------------

  void _changeSahur(SahurAlarmConfig next) {
    setState(() => _sahur = next);
    final l10n = AppLocalizations.of(context)!;
    final location = context.read<LocationProvider>().location;
    final settings = context.read<SettingsProvider>().settings;
    final messenger = ScaffoldMessenger.of(context);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      final config = _sahur;
      _saving = _saving.then((_) async {
        try {
          await _repository.saveSahur(config);
          if (config.enabled && !_permissionsAsked) {
            _permissionsAsked = true;
            final state = await _requestAlarmPermissions();
            if (state == 'denied') {
              messenger.showSnackBar(alarmSnackBar(l10n.paAlarmKitDenied));
            }
          }
          if (location == null) return;
          await rescheduleSavedAlarms(
            scheduler: AlarmScheduler(
              plugin: NotificationService().plugin,
              dateTimeProvider: widget.dateTimeProvider,
              alarmKit: _alarmKit,
            ),
            repository: _repository,
            location: location,
            settings: settings,
            l10n: l10n,
          );
        } catch (error) {
          debugPrint('[Sahur] save failed: $error');
        }
      });
    });
  }

  /// Same consent steps as the alarm setup screen: AlarmKit (iOS 26+),
  /// notifications, and Android's exact-alarm / full-screen permissions.
  Future<String> _requestAlarmPermissions() async {
    var state = 'unsupported';
    try {
      state = await _alarmKit.requestAuthorization();
      await Permission.notification.request();
      await NotificationService().requestAlarmPlatformPermissions();
    } catch (error) {
      debugPrint('[Sahur] permission request skipped: $error');
    }
    return state;
  }

  /// The next morning the sahur alarm will ring, with its time.
  DateTime? _nextSahurAlarm(DateTime now) {
    final r = _ramadan;
    if (r == null) return null;
    for (var i = 0; i < r.days.length; i++) {
      final fire = _times[i].fajr.subtract(
            Duration(minutes: _sahur.minutesBefore),
          );
      if (fire.isAfter(now)) return fire;
    }
    return null;
  }

  // --- build -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final location = context.watch<LocationProvider>().location;
    final settings = context.watch<SettingsProvider>().settings;

    return Scaffold(
      backgroundColor: kAlarmNightGradient.last,
      body: AlarmNightBackground(
        child: SafeArea(
          bottom: false,
          child: location == null
              ? _noLocation(l10n)
              : _content(l10n, location, settings),
        ),
      ),
    );
  }

  Widget _noLocation(AppLocalizations l10n) => Column(
        children: [
          _topBar(),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.paNeedLocation,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(color: kAlarmTextDim, fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _topBar() => Align(
        alignment: AlignmentDirectional.centerStart,
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: kAlarmText,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      );

  Widget _content(
    AppLocalizations l10n,
    LocationModel location,
    SettingsModel settings,
  ) {
    _ensureMonth(location, settings);
    final ramadan = _ramadan!;
    final now = widget.dateTimeProvider.now();
    final locale = l10n.localeName;

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverToBoxAdapter(child: _topBar()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              children: [
                Text(
                  l10n.imsakiyeTitle.toUpperCase(),
                  style: GoogleFonts.cinzel(
                    color: kAlarmGoldBright,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: kAlarmGold.withValues(alpha: 0.45),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.imsakiyeRamadanYear(ramadan.hijriYear)}  ·  '
                  '${location.cityName}',
                  style: GoogleFonts.manrope(
                    color: kAlarmTextDim,
                    fontSize: 12,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                _hero(l10n, ramadan, now, locale),
                const SizedBox(height: 14),
                _sahurCard(l10n, now, locale),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _HeaderDelegate(_tableHeader(l10n)),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 40),
          sliver: SliverList.builder(
            itemCount: ramadan.days.length,
            itemBuilder: (context, i) => _row(i, ramadan, now, locale),
          ),
        ),
      ],
    );
  }

  // --- hero --------------------------------------------------------------------

  Widget _hero(
    AppLocalizations l10n,
    RamadanPeriod ramadan,
    DateTime now,
    String locale,
  ) {
    final hm = DateFormat.Hm(locale);
    final todayIndex = ramadan.days.indexWhere(
      (d) => d.year == now.year && d.month == now.month && d.day == now.day,
    );
    final inRamadan = todayIndex >= 0;

    String eyebrow;
    String? label;
    Duration? remaining;
    var imsak = _times.first.fajr;
    var iftar = _times.first.maghrib;

    if (!inRamadan) {
      final today = DateTime(now.year, now.month, now.day);
      final days = ramadan.first.difference(today).inDays;
      eyebrow = l10n.imsakiyeStarts(
        DateFormat.MMMMEEEEd(locale).format(ramadan.first),
      );
      label = l10n.imsakiyeUntilRamadan(days);
    } else {
      final t = _times[todayIndex];
      imsak = t.fajr;
      iftar = t.maghrib;
      eyebrow = l10n.imsakiyeDayOf(todayIndex + 1);
      if (now.isBefore(t.fajr)) {
        label = l10n.imsakiyeUntilImsak;
        remaining = t.fajr.difference(now);
      } else if (now.isBefore(t.maghrib)) {
        label = l10n.imsakiyeUntilIftar;
        remaining = t.maghrib.difference(now);
      } else if (todayIndex + 1 < ramadan.days.length) {
        final next = _times[todayIndex + 1];
        imsak = next.fajr;
        label = l10n.imsakiyeUntilImsak;
        remaining = next.fajr.difference(now);
      } else {
        label = l10n.imsakiyeAccepted;
      }
    }

    return AlarmGlassCard(
      glow: true,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        children: [
          Text(
            eyebrow.toUpperCase(),
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: kAlarmGold.withValues(alpha: 0.85),
              fontSize: 11,
              letterSpacing: 2.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.manrope(
              color: kAlarmTextDim,
              fontSize: remaining == null ? 22 : 13,
              fontWeight:
                  remaining == null ? FontWeight.w300 : FontWeight.w500,
            ),
          ),
          if (remaining != null) ...[
            const SizedBox(height: 2),
            Text(
              _clock(remaining),
              style: GoogleFonts.manrope(
                color: kAlarmText,
                fontSize: 46,
                fontWeight: FontWeight.w200,
                letterSpacing: 1,
                fontFeatures: _tabular,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(height: 1, color: kAlarmGold.withValues(alpha: 0.16)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _heroTime(
                  icon: Icons.nightlight_round,
                  label: l10n.imsakiyeImsak,
                  value: hm.format(imsak),
                ),
              ),
              Container(
                width: 1,
                height: 34,
                color: kAlarmGold.withValues(alpha: 0.16),
              ),
              Expanded(
                child: _heroTime(
                  icon: FlutterIslamicIcons.solidCrescentMoon,
                  label: l10n.imsakiyeIftar,
                  value: hm.format(iftar),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroTime({
    required IconData icon,
    required String label,
    required String value,
  }) =>
      Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: kAlarmGold),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: GoogleFonts.manrope(
                  color: kAlarmTextDim,
                  fontSize: 10.5,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.manrope(
              color: kAlarmGoldBright,
              fontSize: 24,
              fontWeight: FontWeight.w500,
              fontFeatures: _tabular,
            ),
          ),
        ],
      );

  static String _clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  // --- sahur card --------------------------------------------------------------

  Widget _sahurCard(AppLocalizations l10n, DateTime now, String locale) {
    final next = _sahur.enabled ? _nextSahurAlarm(now) : null;
    final missions = [
      (DismissMission.none, l10n.paMissionNone),
      (DismissMission.walk, l10n.paMissionWalk),
      (DismissMission.dhikr, l10n.paMissionDhikr),
    ];
    return AlarmGlassCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kAlarmGold.withValues(alpha: 0.12),
                  border: Border.all(color: kAlarmGold.withValues(alpha: 0.3)),
                ),
                child: const Icon(
                  Icons.alarm_rounded,
                  size: 19,
                  color: kAlarmGold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.sahurAlarmTitle,
                      style: GoogleFonts.manrope(
                        color: kAlarmText,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      next != null
                          ? l10n.sahurAlarmNext(
                              '${DateFormat.MMMEd(locale).format(next)}, '
                              '${DateFormat.Hm(locale).format(next)}',
                            )
                          : l10n.sahurAlarmSubtitle,
                      style: GoogleFonts.manrope(
                        color: next != null ? kAlarmGold : kAlarmTextDim,
                        fontSize: 12.5,
                        height: 1.3,
                        fontWeight:
                            next != null ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _sahur.enabled,
                activeTrackColor: kAlarmGold,
                onChanged: (v) => _changeSahur(_sahur.copyWith(enabled: v)),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: !_sahur.enabled
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 14, right: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _caption(l10n.sahurLeadTitle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in kSahurLeadMinutes)
                              _Chip(
                                label: l10n.sahurLeadMinutes(m),
                                selected: _sahur.minutesBefore == m,
                                onTap: () => _changeSahur(
                                  _sahur.copyWith(minutesBefore: m),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _caption(l10n.paMissionTitle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (m, label) in missions)
                              _Chip(
                                label: label,
                                selected: _sahur.mission == m,
                                onTap: () => _changeSahur(
                                  _sahur.copyWith(mission: m),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _caption(String text) => Text(
        text.toUpperCase(),
        style: GoogleFonts.manrope(
          color: kAlarmTextFaint,
          fontSize: 10.5,
          letterSpacing: 1.6,
          fontWeight: FontWeight.w700,
        ),
      );

  // --- table -------------------------------------------------------------------

  Widget _tableHeader(AppLocalizations l10n) {
    final cols = [
      (l10n.imsakiyeImsak, true),
      (l10n.prayerSunrise, false),
      (l10n.prayerDhuhr, false),
      (l10n.prayerAsr, false),
      (l10n.imsakiyeIftar, true),
      (l10n.prayerIsha, false),
    ];
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF070D1A).withValues(alpha: 0.94),
        border: Border(
          bottom: BorderSide(color: kAlarmGold.withValues(alpha: 0.18)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: _dayColWidth, child: _headText(l10n.imsakiyeColDay, false)),
          for (final (t, key) in cols) Expanded(child: _headText(t, key)),
        ],
      ),
    );
  }

  static const double _dayColWidth = 74;

  Widget _headText(String t, bool key) => Text(
        t.toUpperCase(),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.fade,
        softWrap: false,
        style: GoogleFonts.manrope(
          color: key ? kAlarmGold : kAlarmTextFaint,
          fontSize: 9.5,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w800,
        ),
      );

  Widget _row(int i, RamadanPeriod ramadan, DateTime now, String locale) {
    final day = ramadan.days[i];
    final t = _times[i];
    final today = DateTime(now.year, now.month, now.day);
    final isToday = day == today;
    final past = day.isBefore(today);
    final kadir = holyDaysOn(day).any((h) => h.kind == HolyDayKind.kadir);
    final hm = DateFormat.Hm(locale);
    final fade = past ? 0.38 : 1.0;

    Widget time(DateTime v, {bool key = false}) => Text(
          hm.format(v),
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: (key ? kAlarmGoldBright : kAlarmText)
                .withValues(alpha: (key ? 1.0 : 0.82) * fade),
            fontSize: 13.5,
            fontWeight: key ? FontWeight.w700 : FontWeight.w500,
            fontFeatures: _tabular,
          ),
        );

    return Container(
      height: _rowHeight,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isToday
            ? kAlarmGold.withValues(alpha: 0.10)
            : (i.isEven
                ? Colors.white.withValues(alpha: 0.025)
                : Colors.transparent),
        border: isToday
            ? Border.all(color: kAlarmGold.withValues(alpha: 0.5))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: _dayColWidth,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '${i + 1}',
                    style: GoogleFonts.cinzel(
                      color: kAlarmGold.withValues(alpha: fade),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat.MMMd(locale).format(day),
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: GoogleFonts.manrope(
                          color: kAlarmText.withValues(alpha: 0.9 * fade),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            DateFormat.E(locale).format(day),
                            style: GoogleFonts.manrope(
                              color: kAlarmTextFaint.withValues(
                                alpha: 0.5 * fade + 0.1,
                              ),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (kadir) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.star_rounded,
                              size: 11,
                              color: kAlarmGold.withValues(alpha: fade),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: time(t.fajr, key: true)),
          Expanded(child: time(t.sunrise)),
          Expanded(child: time(t.dhuhr)),
          Expanded(child: time(t.asr)),
          Expanded(child: time(t.maghrib, key: true)),
          Expanded(child: time(t.isha)),
        ],
      ),
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate(this.child);
  final Widget child;

  @override
  double get minExtent => 36;
  @override
  double get maxExtent => 36;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: child,
      );

  @override
  bool shouldRebuild(covariant _HeaderDelegate old) => true;
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected
              ? kAlarmGold.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: selected
                ? kAlarmGold.withValues(alpha: 0.7)
                : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.manrope(
            color: selected ? kAlarmGoldBright : kAlarmTextDim,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
