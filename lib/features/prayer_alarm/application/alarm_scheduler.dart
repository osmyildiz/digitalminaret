import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/date_time_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/alarm_config.dart';
import '../domain/alarm_sounds.dart';
import '../domain/night_window.dart';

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

/// One concrete alarm to be placed on the OS queue.
class PlannedAlarm {
  const PlannedAlarm({
    required this.id,
    required this.kind,
    required this.fireTime,
    required this.deadline,
    required this.requiredSteps,
    required this.requireWalk,
  });

  final int id;
  final AlarmKind kind;
  final DateTime fireTime;

  /// Fajr (tahajjud) or Shuruq (sabah) — the escalation/handoff boundary.
  final DateTime deadline;
  final int requiredSteps;

  /// Whether dismissing needs the walking task (vs. plain tap-to-dismiss).
  final bool requireWalk;

  /// Routed to the ring screen on launch:
  /// prefix:kind:deadlineMs:steps:id:walk.
  String get payload =>
      '$payloadPrefix:${kind.name}:${deadline.millisecondsSinceEpoch}:'
      '$requiredSteps:$id:${requireWalk ? 1 : 0}';

  static const String payloadPrefix = 'prayer_alarm';
}

/// Parsed alarm payload (null if the payload isn't ours / is malformed).
class AlarmLaunch {
  const AlarmLaunch({
    required this.kind,
    required this.deadline,
    required this.requiredSteps,
    required this.id,
    required this.requireWalk,
  });

  final AlarmKind kind;
  final DateTime deadline;
  final int requiredSteps;

  /// The notification ID that fired, so the ring screen can clear exactly it.
  final int id;

  /// Whether dismissing needs the walking task.
  final bool requireWalk;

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
    final walk = int.tryParse(parts[5]);
    if (kind == null || ms == null || steps == null || id == null ||
        walk == null) {
      return null;
    }
    return AlarmLaunch(
      kind: kind,
      deadline: DateTime.fromMillisecondsSinceEpoch(ms),
      requiredSteps: steps,
      id: id,
      requireWalk: walk != 0,
    );
  }
}

/// Schedules the Tahajjud + Sabah alarms as exact, full-screen-intent
/// notifications (SPEC §2–§4) for the next few nights.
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
    this.horizonNights = 14,
    this.maxPerKind = 3,
  })  : _plugin = plugin,
        _clock = dateTimeProvider;

  final FlutterLocalNotificationsPlugin _plugin;
  final DateTimeProvider _clock;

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
  List<PlannedAlarm> plan({
    required AlarmConfig tahajjud,
    required AlarmConfig sabah,
    required PrayerTimesForDate timesFor,
  }) {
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
            id: _tahajjudBaseId + tCount * _occSpacing,
            kind: AlarmKind.tahajjud,
            fireTime: tTime,
            deadline: window.fajrNext,
            requiredSteps: tahajjud.effectiveRequiredSteps,
            requireWalk: tahajjud.requireWalk,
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
            id: _sabahBaseId + sCount * _occSpacing,
            kind: AlarmKind.sabah,
            fireTime: sTime,
            deadline: window.shuruq,
            requiredSteps: sabah.effectiveRequiredSteps,
            requireWalk: sabah.requireWalk,
          ));
          sCount++;
        }
      }
    }
    return planned;
  }

  /// Cancel previously-scheduled alarms (this module's ID range only) and
  /// re-place them from the current configs.
  Future<void> reschedule({
    required AlarmConfig tahajjud,
    required AlarmConfig sabah,
    required PrayerTimesForDate timesFor,
    required AlarmSound sound,
    required AppLocalizations l10n,
  }) async {
    await cancelAll();
    await _ensureChannel(sound);
    final alarms = plan(tahajjud: tahajjud, sabah: sabah, timesFor: timesFor);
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
          kind: alarm.kind,
          sound: sound,
          l10n: l10n,
        );
      }
    }
  }

  Future<void> cancelAll() async {
    for (var o = 0; o < maxPerKind; o++) {
      await cancelRinging(_tahajjudBaseId + o * _occSpacing);
      await cancelRinging(_sabahBaseId + o * _occSpacing);
    }
    await cancelRinging(_snoozeId);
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
    required bool requireWalk,
    required int requiredSteps,
    required AlarmSound sound,
    required AppLocalizations l10n,
  }) async {
    await _ensureChannel(sound);
    final fire = _clock.now().add(after);
    await _scheduleChain(
      PlannedAlarm(
        id: _testId,
        kind: kind,
        fireTime: fire,
        deadline: fire.add(const Duration(minutes: 20)),
        requiredSteps: requiredSteps,
        requireWalk: requireWalk,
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
  }

  /// Re-fire the same alarm after a snooze interval (SPEC §4). Reuses a single
  /// snooze ID so repeated snoozes replace one another.
  Future<void> scheduleSnooze({
    required AlarmKind kind,
    required DateTime fireTime,
    required DateTime deadline,
    required int requiredSteps,
    required bool requireWalk,
    required AlarmSound sound,
    required AppLocalizations l10n,
  }) async {
    await _ensureChannel(sound);
    await _scheduleChain(
      PlannedAlarm(
        id: _snoozeId,
        kind: kind,
        fireTime: fireTime,
        deadline: deadline,
        requiredSteps: requiredSteps,
        requireWalk: requireWalk,
      ),
      sound,
      l10n,
    );
  }

  static const int _snoozeId = 9300;
  static const int _testId = 9400;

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
        kind: base.kind,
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

  Future<void> _postAlarmNotification({
    required int notifId,
    required DateTime fireTime,
    required String payload,
    required AlarmKind kind,
    required AlarmSound sound,
    required AppLocalizations l10n,
  }) async {
    final isTahajjud = kind == AlarmKind.tahajjud;
    final title =
        isTahajjud ? l10n.paRingTahajjudHeadline : l10n.paRingSabahHeadline;
    final body = isTahajjud ? l10n.paNotifTahajjudBody : l10n.paNotifSabahBody;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelIdFor(sound),
        l10n.paTitle,
        channelDescription: l10n.paNotifChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(sound.androidRaw),
        enableVibration: true,
        // USAGE_ALARM plays on the alarm stream, which pierces Do-Not-Disturb
        // (SPEC §10 DND override) without a special entitlement.
        audioAttributesUsage: AudioAttributesUsage.alarm,
        ongoing: true,
        icon: 'ic_launcher',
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
