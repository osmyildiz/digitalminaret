import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/enums/prayer_type.dart';
import '../../../core/time/date_time_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../data/alarm_kit_service.dart';
import '../domain/alarm_config.dart';
import '../domain/alarm_sounds.dart';
import '../domain/night_window.dart';
import '../domain/prayer_time_alarm_config.dart';
import '../domain/sahur_alarm_config.dart';
import 'snooze_engine.dart';

/// The three instants this module needs out of a day's prayer times.
class PrayerDayTimes {
  const PrayerDayTimes({
    required this.fajr,
    required this.sunrise,
    required this.maghrib,
  });

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime maghrib;
}

/// Supplies prayer times for an arbitrary date. The caller binds this to the
/// existing AdhanService + the user's location/method/madhab, so the
/// scheduler never depends on those directly and stays unit-testable.
typedef PrayerTimesForDate = PrayerDayTimes Function(DateTime date);

/// The five displayed prayer times of a date (for the prayer-time alarms).
typedef AllPrayerTimesForDate = Map<PrayerType, DateTime> Function(
  DateTime date,
);

/// One optional prayer-time alarm (no walking task, no ring screen).
class PlannedPrayerTimeAlarm {
  const PlannedPrayerTimeAlarm({
    required this.id,
    required this.prayer,
    required this.fireTime,
  });

  final int id;
  final PrayerType prayer;
  final DateTime fireTime;

  /// Deliberately NOT [PlannedAlarm.payloadPrefix]: tapping one of these must
  /// not open the walk-to-dismiss ring screen.
  String get payload => '$payloadPrefix:${prayer.name}';

  static const String payloadPrefix = 'prayer_time_alarm';
}

/// One concrete alarm to be placed on the OS queue.
class PlannedAlarm {
  const PlannedAlarm({
    required this.id,
    required this.kind,
    required this.fireTime,
    required this.deadline,
    required this.requiredSteps,
    required this.mission,
  });

  final int id;
  final AlarmKind kind;
  final DateTime fireTime;

  /// Fajr (tahajjud) or Shuruq (sabah) — the escalation/handoff boundary.
  final DateTime deadline;
  final int requiredSteps;

  /// What the ring screen asks for before the alarm stops.
  final DismissMission mission;

  /// Routed to the ring screen on launch:
  /// prefix:kind:deadlineMs:steps:id:mission. The last field used to be a
  /// 0/1 walk flag; [DismissMission.walk] has index 1, so old payloads still
  /// parse to the same thing.
  String get payload =>
      '$payloadPrefix:${kind.name}:${deadline.millisecondsSinceEpoch}:'
      '$requiredSteps:$id:${mission.index}';

  static const String payloadPrefix = 'prayer_alarm';
}

/// Parsed alarm payload (null if the payload isn't ours / is malformed).
class AlarmLaunch {
  const AlarmLaunch({
    required this.kind,
    required this.deadline,
    required this.requiredSteps,
    required this.id,
    required this.mission,
  });

  final AlarmKind kind;
  final DateTime deadline;
  final int requiredSteps;

  /// The notification ID that fired, so the ring screen can clear exactly it.
  final int id;

  /// What the ring screen asks for before the alarm stops.
  final DismissMission mission;

  static AlarmLaunch? tryParse(String? payload) {
    if (payload == null || !payload.startsWith(PlannedAlarm.payloadPrefix)) {
      return null;
    }
    final parts = payload.split(':');
    if (parts.length != 6) return null;
    final kind = AlarmKind.values.where((k) => k.name == parts[1]).firstOrNull;
    final ms = int.tryParse(parts[2]);
    final steps = int.tryParse(parts[3]);
    final id = int.tryParse(parts[4]);
    final mission = int.tryParse(parts[5]);
    if (kind == null || ms == null || steps == null || id == null ||
        mission == null) {
      return null;
    }
    return AlarmLaunch(
      kind: kind,
      deadline: DateTime.fromMillisecondsSinceEpoch(ms),
      requiredSteps: steps,
      id: id,
      mission: DismissMission.fromIndex(mission),
    );
  }
}

/// Schedules the Tahajjud + Sabah alarms (SPEC §2–§4) for the next few nights,
/// plus the optional prayer-time alarms.
///
/// On iOS 26+, once the user has allowed it, every alarm goes to AlarmKit:
/// real system alarms that ring through Silent mode and Focus. Everywhere
/// else (Android, older iOS, AlarmKit denied) they are exact,
/// full-screen-intent notifications as described below.
///
/// Scheduling engine choice (SPEC §12): we reuse `flutter_local_notifications`
/// — already the app's scheduler, supports `exactAllowWhileIdle` + full-screen
/// intent + alarm-usage audio (DND override) — instead of adding a second
/// engine (`android_alarm_manager_plus`) that would duplicate it. iOS uses a
/// critical interruption level which silently degrades to a loud default when
/// the special entitlement isn't granted.
class AlarmScheduler {
  AlarmScheduler({
    required FlutterLocalNotificationsPlugin plugin,
    required DateTimeProvider dateTimeProvider,
    AlarmKitService? alarmKit,
    this.horizonNights = 14,
    this.maxPerKind = 3,
    this.alarmKitPerKind = 7,
    this.prayerTimeDays = 7,
  })  : _plugin = plugin,
        _clock = dateTimeProvider,
        _alarmKit = alarmKit;

  final FlutterLocalNotificationsPlugin _plugin;
  final DateTimeProvider _clock;
  final AlarmKitService? _alarmKit;

  /// Occurrences per kind placed in AlarmKit. System alarms don't count
  /// against the 64-pending notification budget and need no chain, so a
  /// full week is pre-scheduled.
  final int alarmKitPerKind;

  /// Days of prayer-time alarms placed ahead (AlarmKit only; the
  /// notification fallback places just the next 24 hours to respect the
  /// iOS pending budget).
  final int prayerTimeDays;

  /// How many nights ahead to scan for selected weekdays. 14 covers any
  /// weekly recurrence (every day → finds the next few; once-a-week → finds
  /// the next two occurrences).
  final int horizonNights;

  /// Cap on pre-scheduled occurrences *per alarm kind*. Bounds the iOS
  /// 64-pending budget impact (≤ maxPerKind × 2 alarm notifications) while
  /// still giving "set and forget" continuity across reopens.
  final int maxPerKind;

  // One channel PER sound. Android channels are immutable once created, so a
  // user-selectable sound can't live on a single channel — instead each tone
  // gets its own channel id and the scheduler posts to the chosen one.
  static String _channelIdFor(AlarmSound sound) =>
      'prayer_alarm_${sound.id}';
  static const String channelName = 'Namaz Alarmı';

  /// Each alarm is posted as a CHAIN of [chainRepeats] notifications,
  /// [chainInterval] apart, so the sound keeps re-starting (~30s each on iOS)
  /// until the user reacts — then the whole chain is cancelled. iOS caps a
  /// single notification sound at 30s, so this is the only way to "keep
  /// ringing". The chain occupies notification IDs base..base+chainRepeats-1.
  static const int chainRepeats = 10; // ~5 minutes at 30s spacing
  static const Duration chainInterval = Duration(seconds: 30);

  /// Spacing between occurrence base IDs — must exceed [chainRepeats] so the
  /// chains of different occurrences never overlap.
  static const int _occSpacing = 20;
  static const int _tahajjudBaseId = 9100; // occ o → 9100, 9120, 9140
  static const int _sabahBaseId = 9200; //    occ o → 9200, 9220, 9240

  /// Sahur alarms: 9600 + occ × [_occSpacing] (notifications, ≤ 9649) or
  /// 9600 + occ (AlarmKit).
  static const int _sahurBaseId = 9600;

  /// Prayer-time alarms: 9500 + prayerIndex × 20 + day (day < 20).
  static const int _prayerTimeBaseId = 9500;
  static const int _prayerTimeSpacing = 20;

  /// Build the Shariah night that *starts* on [eveningDate]'s Maghrib.
  static NightWindow buildNight(
    DateTime eveningDate,
    PrayerTimesForDate timesFor,
  ) {
    final today = timesFor(eveningDate);
    final next = timesFor(eveningDate.add(const Duration(days: 1)));
    return NightWindow(
      maghrib: today.maghrib,
      fajrNext: next.fajr,
      shuruq: next.sunrise,
    );
  }

  /// PURE: the concrete alarms to place. Scans up to [horizonNights] nights,
  /// keeping a fire time only when it is in the future AND its weekday is in
  /// the alarm's selected [AlarmConfig.days], capped at [maxPerKind] per kind.
  /// The relevant weekday is the day the alarm *fires* (the morning you wake).
  /// Exposed for unit testing without touching the notification plugin.
  ///
  /// [perKind] / [occSpacing] default to the notification layout; the
  /// AlarmKit path passes its own (more occurrences, no chain → spacing 1).
  List<PlannedAlarm> plan({
    required AlarmConfig tahajjud,
    required AlarmConfig sabah,
    required PrayerTimesForDate timesFor,
    int? perKind,
    int occSpacing = _occSpacing,
  }) {
    final maxPerKind = perKind ?? this.maxPerKind;
    final now = _clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final planned = <PlannedAlarm>[];
    var tCount = 0;
    var sCount = 0;

    for (var i = 0; i < horizonNights; i++) {
      if (tCount >= maxPerKind && sCount >= maxPerKind) break;
      final eveningDate = today.add(Duration(days: i));
      final window = buildNight(eveningDate, timesFor);

      if (tCount < maxPerKind) {
        final tTime = tahajjud.resolveFireTime(window);
        if (tTime != null &&
            tTime.isAfter(now) &&
            tahajjud.firesOn(tTime.weekday)) {
          planned.add(PlannedAlarm(
            id: _tahajjudBaseId + tCount * occSpacing,
            kind: AlarmKind.tahajjud,
            fireTime: tTime,
            deadline: window.fajrNext,
            requiredSteps: tahajjud.effectiveRequiredSteps,
            mission: tahajjud.mission,
          ));
          tCount++;
        }
      }

      if (sCount < maxPerKind) {
        final sTime = sabah.resolveFireTime(window);
        if (sTime != null &&
            sTime.isAfter(now) &&
            sabah.firesOn(sTime.weekday)) {
          planned.add(PlannedAlarm(
            id: _sabahBaseId + sCount * occSpacing,
            kind: AlarmKind.sabah,
            fireTime: sTime,
            deadline: window.shuruq,
            requiredSteps: sabah.effectiveRequiredSteps,
            mission: sabah.mission,
          ));
          sCount++;
        }
      }
    }
    return planned;
  }

  /// PURE: the optional prayer-time alarms for the next [days] days, each
  /// [PrayerTimeAlarmConfig.minutesBefore] ahead of its prayer, future only.
  List<PlannedPrayerTimeAlarm> planPrayerTimes({
    required PrayerTimeAlarmConfig config,
    required AllPrayerTimesForDate allTimesFor,
    required int days,
  }) {
    if (!config.isActive) return const [];
    final now = _clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final planned = <PlannedPrayerTimeAlarm>[];
    for (var d = 0; d < days && d < _prayerTimeSpacing; d++) {
      final times = allTimesFor(today.add(Duration(days: d)));
      for (var p = 0; p < kAlarmablePrayers.length; p++) {
        final prayer = kAlarmablePrayers[p];
        final at = times[prayer];
        if (at == null || !config.prayers.contains(prayer)) continue;
        final fire = at.subtract(Duration(minutes: config.minutesBefore));
        if (!fire.isAfter(now)) continue;
        planned.add(PlannedPrayerTimeAlarm(
          id: _prayerTimeBaseId + p * _prayerTimeSpacing + d,
          prayer: prayer,
          fireTime: fire,
        ));
      }
    }
    planned.sort((a, b) => a.fireTime.compareTo(b.fireTime));
    return planned;
  }

  /// PURE: the sahur alarms for the Ramadan mornings among the next
  /// [horizonNights] days, [SahurAlarmConfig.minutesBefore] ahead of imsak
  /// ([imsakFor] gives the displayed Fajr of a date), future only, at most
  /// [perKind] of them. [isRamadan] decides per morning (the day you fast).
  List<PlannedAlarm> planSahur({
    required SahurAlarmConfig config,
    required DateTime Function(DateTime date) imsakFor,
    required bool Function(DateTime date) isRamadan,
    int? perKind,
    int occSpacing = _occSpacing,
  }) {
    if (!config.enabled) return const [];
    final max = perKind ?? maxPerKind;
    final now = _clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final planned = <PlannedAlarm>[];
    for (var i = 0; i <= horizonNights && planned.length < max; i++) {
      final morning = today.add(Duration(days: i));
      if (!isRamadan(morning)) continue;
      final imsak = imsakFor(morning);
      final fire = imsak.subtract(Duration(minutes: config.minutesBefore));
      if (!fire.isAfter(now)) continue;
      planned.add(PlannedAlarm(
        id: _sahurBaseId + planned.length * occSpacing,
        kind: AlarmKind.sahur,
        fireTime: fire,
        deadline: imsak,
        requiredSteps: kDefaultTahajjudSteps,
        mission: config.mission,
      ));
    }
    return planned;
  }

  /// Whether alarms go to AlarmKit (iOS 26+, user allowed it).
  Future<bool> get usesAlarmKit async =>
      _alarmKit != null && await _alarmKit.isAvailable;

  /// Cancel previously-scheduled alarms (this module's ID range only) and
  /// re-place them from the current configs.
  Future<void> reschedule({
    required AlarmConfig tahajjud,
    required AlarmConfig sabah,
    required PrayerTimesForDate timesFor,
    required AlarmSound sound,
    required AppLocalizations l10n,
    PrayerTimeAlarmConfig prayerTimes = const PrayerTimeAlarmConfig(),
    AllPrayerTimesForDate? allTimesFor,
    SahurAlarmConfig sahur = const SahurAlarmConfig(),
    bool Function(DateTime date)? isRamadan,
  }) async {
    DateTime imsakFor(DateTime d) => allTimesFor!(d)[PrayerType.fajr]!;
    final canPlanSahur = allTimesFor != null && isRamadan != null;
    final kitMode = await usesAlarmKit;
    // Replanning reuses ids by occurrence order, so it would overwrite an
    // alarm the user is snoozing right now. Try again on the next resume.
    if (kitMode && await _alarmKit!.hasActiveAlarm()) return;

    await cancelAll();

    if (kitMode) {
      final kit = <AlarmKitAlarm>[
        for (final a in plan(
          tahajjud: tahajjud,
          sabah: sabah,
          timesFor: timesFor,
          perKind: alarmKitPerKind,
          occSpacing: 1,
        ))
          _kitAlarm(a, sound, l10n),
        if (allTimesFor != null)
          for (final p in planPrayerTimes(
            config: prayerTimes,
            allTimesFor: allTimesFor,
            days: prayerTimeDays,
          ))
            _kitPrayerTimeAlarm(p, prayerTimes, sound, l10n),
        if (canPlanSahur)
          for (final a in planSahur(
            config: sahur,
            imsakFor: imsakFor,
            isRamadan: isRamadan,
            perKind: alarmKitPerKind,
            occSpacing: 1,
          ))
            _kitAlarm(a, sound, l10n),
      ];
      await _alarmKit!.schedule(kit);
      return;
    }

    await _ensureChannel(sound);
    final alarms = [
      ...plan(tahajjud: tahajjud, sabah: sabah, timesFor: timesFor),
      if (canPlanSahur)
        ...planSahur(config: sahur, imsakFor: imsakFor, isRamadan: isRamadan),
    ];
    // Only the SOONEST occurrence of each kind gets the full repeating chain
    // (that's the one firing next, which must keep ringing). Later occurrences
    // are single pings to stay within the iOS 64-pending budget alongside the
    // prayer notifications; they're upgraded to chains when the app
    // reschedules before those nights.
    final chained = <AlarmKind>{};
    for (final alarm in alarms) {
      if (chained.add(alarm.kind)) {
        await _scheduleChain(alarm, sound, l10n);
      } else {
        await _postAlarmNotification(
          notifId: alarm.id,
          fireTime: alarm.fireTime,
          payload: alarm.payload,
          title: _alarmTitle(alarm.kind, l10n),
          body: _alarmBody(alarm.kind, l10n),
          sound: sound,
          l10n: l10n,
        );
      }
    }

    // Prayer-time fallback: one plain alarm-tone notification per prayer for
    // the next 24 hours only (≤ 5), so the iOS 64-pending budget still fits
    // the regular prayer notifications.
    if (allTimesFor != null) {
      final cutoff = _clock.now().add(const Duration(hours: 24));
      for (final p in planPrayerTimes(
        config: prayerTimes,
        allTimesFor: allTimesFor,
        days: 2,
      ).where((p) => p.fireTime.isBefore(cutoff))) {
        await _postAlarmNotification(
          notifId: p.id,
          fireTime: p.fireTime,
          payload: p.payload,
          title: _prayerTimeTitle(p.prayer, prayerTimes.minutesBefore, l10n),
          body: l10n.paTitle,
          sound: sound,
          l10n: l10n,
          fullScreen: false,
        );
      }
    }
  }

  Future<void> cancelAll() async {
    for (var o = 0; o < maxPerKind; o++) {
      await cancelRinging(_tahajjudBaseId + o * _occSpacing);
      await cancelRinging(_sabahBaseId + o * _occSpacing);
      await cancelRinging(_sahurBaseId + o * _occSpacing);
    }
    await cancelRinging(_snoozeId);
    for (final id in _prayerTimeIds) {
      await _plugin.cancel(id);
    }
    await _alarmKit?.cancel([
      for (var o = 0; o < alarmKitPerKind; o++) ...[
        _tahajjudBaseId + o,
        _sabahBaseId + o,
        _sahurBaseId + o,
      ],
      _snoozeId,
      ..._prayerTimeIds,
    ]);
    // Note: a pending TEST alarm (_testId) is intentionally NOT cancelled here
    // so a reschedule doesn't wipe a demo the user just set.
  }

  /// Fire a one-off TEST alarm [after] from now, through the exact same
  /// full-screen-intent path as a real alarm — so the user can verify the
  /// whole pipeline works on their device without waiting for the night.
  /// Deadline is set 20 min past fire time so the ring screen's countdown,
  /// escalation and snooze behave normally.
  Future<void> scheduleTest({
    required Duration after,
    required AlarmKind kind,
    required DismissMission mission,
    required int requiredSteps,
    required AlarmSound sound,
    required AppLocalizations l10n,
  }) async {
    final fire = _clock.now().add(after);
    await _placeRinging(
      PlannedAlarm(
        id: _testId,
        kind: kind,
        fireTime: fire,
        deadline: fire.add(const Duration(minutes: 20)),
        requiredSteps: requiredSteps,
        mission: mission,
      ),
      sound,
      l10n,
    );
  }

  /// Cancel the whole notification chain for the alarm whose base id is
  /// [baseId] (used when the user dismisses by walking, snoozes, or on Fajr
  /// handoff) — this stops the repeating sound.
  Future<void> cancelRinging(int baseId) async {
    for (var i = 0; i < chainRepeats; i++) {
      await _plugin.cancel(baseId + i);
    }
    await _alarmKit?.cancel([baseId]);
  }

  /// Re-fire the same alarm after a snooze interval (SPEC §4). Reuses a single
  /// snooze ID so repeated snoozes replace one another.
  Future<void> scheduleSnooze({
    required AlarmKind kind,
    required DateTime fireTime,
    required DateTime deadline,
    required int requiredSteps,
    required DismissMission mission,
    required AlarmSound sound,
    required AppLocalizations l10n,
  }) async {
    await _placeRinging(
      PlannedAlarm(
        id: _snoozeId,
        kind: kind,
        fireTime: fireTime,
        deadline: deadline,
        requiredSteps: requiredSteps,
        mission: mission,
      ),
      sound,
      l10n,
    );
  }

  static const int _snoozeId = 9300;
  static const int _testId = 9400;

  static final List<int> _prayerTimeIds = [
    for (var p = 0; p < kAlarmablePrayers.length; p++)
      for (var d = 0; d < _prayerTimeSpacing; d++)
        _prayerTimeBaseId + p * _prayerTimeSpacing + d,
  ];

  /// A one-off ringing alarm (test / snooze): a single AlarmKit alarm when
  /// available, else the repeating notification chain.
  Future<void> _placeRinging(
    PlannedAlarm alarm,
    AlarmSound sound,
    AppLocalizations l10n,
  ) async {
    if (await usesAlarmKit) {
      await _alarmKit!.cancel([alarm.id]);
      await _alarmKit.schedule([_kitAlarm(alarm, sound, l10n)]);
      return;
    }
    await _ensureChannel(sound);
    await _scheduleChain(alarm, sound, l10n);
  }

  /// Mission alarms (walk, dhikr, …) open the ring screen when stopped (the
  /// system snooze would skip the mission, so they snooze from the ring
  /// screen instead). Plain alarms keep the system snooze button.
  AlarmKitAlarm _kitAlarm(
    PlannedAlarm a,
    AlarmSound sound,
    AppLocalizations l10n,
  ) =>
      AlarmKitAlarm(
        id: a.id,
        fireTime: a.fireTime,
        kind: a.kind.name,
        title: _alarmTitle(a.kind, l10n),
        payload: a.payload,
        sound: sound.iosFileName,
        openOnStop: a.mission.opensApp,
        stopIcon: _stopIcon(a.mission),
        snooze: a.mission.opensApp ? null : SnoozeEngine.kFreeSnoozeInterval,
        stopLabel: _stopLabel(a.mission, l10n),
        snoozeLabel: l10n.paRingSnooze,
      );

  AlarmKitAlarm _kitPrayerTimeAlarm(
    PlannedPrayerTimeAlarm p,
    PrayerTimeAlarmConfig config,
    AlarmSound sound,
    AppLocalizations l10n,
  ) =>
      AlarmKitAlarm(
        id: p.id,
        fireTime: p.fireTime,
        kind: p.prayer.name,
        title: _prayerTimeTitle(p.prayer, config.minutesBefore, l10n),
        payload: p.payload,
        sound: sound.iosFileName,
        snooze: SnoozeEngine.kFreeSnoozeInterval,
        stopLabel: l10n.paRingDismiss,
        snoozeLabel: l10n.paRingSnooze,
      );

  static String _stopLabel(DismissMission m, AppLocalizations l10n) =>
      switch (m) {
        DismissMission.none => l10n.paRingDismiss,
        DismissMission.walk => l10n.paRingWalkToStop,
        DismissMission.dhikr => l10n.paRingDhikrToStop,
        DismissMission.sink => l10n.paRingSinkToStop,
      };

  static String? _stopIcon(DismissMission m) => switch (m) {
        DismissMission.none => null,
        DismissMission.walk => 'figure.walk',
        DismissMission.dhikr => 'hand.tap.fill',
        DismissMission.sink => 'drop.fill',
      };

  static String _alarmTitle(AlarmKind kind, AppLocalizations l10n) =>
      switch (kind) {
        AlarmKind.tahajjud => l10n.paRingTahajjudHeadline,
        AlarmKind.sabah => l10n.paRingSabahHeadline,
        AlarmKind.sahur => l10n.sahurRingHeadline,
      };

  static String _prayerTimeTitle(
    PrayerType prayer,
    int minutesBefore,
    AppLocalizations l10n,
  ) {
    final name = prayerDisplayName(prayer, l10n);
    return minutesBefore > 0
        ? l10n.paPrayerAlarmSoon(name, minutesBefore)
        : l10n.paPrayerAlarmNow(name);
  }

  /// Localized prayer name for the alarm titles and the setup screen.
  static String prayerDisplayName(PrayerType prayer, AppLocalizations l10n) {
    switch (prayer) {
      case PrayerType.fajr:
        return l10n.prayerFajr;
      case PrayerType.sunrise:
        return l10n.prayerSunrise;
      case PrayerType.dhuhr:
        return l10n.prayerDhuhr;
      case PrayerType.asr:
        return l10n.prayerAsr;
      case PrayerType.maghrib:
        return l10n.prayerMaghrib;
      case PrayerType.isha:
        return l10n.prayerIsha;
    }
  }

  /// Post the full repeating chain for [base]: [chainRepeats] notifications
  /// spaced [chainInterval] apart. Every link carries the SAME payload (with
  /// the base id), so any tap opens the ring screen and dismissing cancels the
  /// whole chain via [cancelRinging].
  Future<void> _scheduleChain(
    PlannedAlarm base,
    AlarmSound sound,
    AppLocalizations l10n,
  ) async {
    for (var i = 0; i < chainRepeats; i++) {
      await _postAlarmNotification(
        notifId: base.id + i,
        fireTime: base.fireTime.add(chainInterval * i),
        payload: base.payload,
        title: _alarmTitle(base.kind, l10n),
        body: _alarmBody(base.kind, l10n),
        sound: sound,
        l10n: l10n,
      );
    }
  }

  /// Create the per-sound channel (idempotent) with the chosen tone on the
  /// alarm stream. Android-only; no-op elsewhere.
  Future<void> _ensureChannel(AlarmSound sound) async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        _channelIdFor(sound),
        channelName,
        description: 'Tahajjud and morning prayer alarms',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(sound.androidRaw),
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
    );
  }

  static String _alarmBody(AlarmKind kind, AppLocalizations l10n) =>
      switch (kind) {
        AlarmKind.tahajjud => l10n.paNotifTahajjudBody,
        AlarmKind.sabah => l10n.paNotifSabahBody,
        AlarmKind.sahur => l10n.sahurNotifBody,
      };

  Future<void> _postAlarmNotification({
    required int notifId,
    required DateTime fireTime,
    required String payload,
    required String title,
    required String body,
    required AlarmSound sound,
    required AppLocalizations l10n,
    bool fullScreen = true,
  }) async {

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelIdFor(sound),
        l10n.paTitle,
        channelDescription: l10n.paNotifChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: fullScreen,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(sound.androidRaw),
        enableVibration: true,
        // USAGE_ALARM plays on the alarm stream, which pierces Do-Not-Disturb
        // (SPEC §10 DND override) without a special entitlement.
        audioAttributesUsage: AudioAttributesUsage.alarm,
        ongoing: fullScreen,
        // No icon here: 'ic_launcher' is a mipmap, not a drawable, so the
        // plugin threw invalid_icon and no alarm was ever scheduled. Left
        // null it uses the default set at init (@mipmap/ic_launcher).
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        presentBanner: true,
        // Chosen bundled alarm tone (installed to Library/Sounds at runtime).
        sound: sound.iosFileName,
        // Critical pierces silent/DND when Apple grants the entitlement;
        // otherwise it degrades to a loud default alert (the fallback).
        interruptionLevel: InterruptionLevel.critical,
      ),
    );

    final when = tz.TZDateTime.from(fireTime, tz.local);
    try {
      await _plugin.zonedSchedule(
        notifId,
        title,
        body,
        when,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (_) {
      // Exact alarms may be denied (Android 14 special access not granted).
      await _plugin.zonedSchedule(
        notifId,
        title,
        body,
        when,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    }
  }
}
