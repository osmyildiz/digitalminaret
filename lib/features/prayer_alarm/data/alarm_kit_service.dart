import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One system alarm handed to AlarmKit.
class AlarmKitAlarm {
  const AlarmKitAlarm({
    required this.id,
    required this.fireTime,
    required this.kind,
    required this.title,
    required this.payload,
    required this.stopLabel,
    this.sound,
    this.openOnStop = false,
    this.stopIcon,
    this.snooze,
    this.snoozeLabel = '',
  });

  final int id;
  final DateTime fireTime;

  /// Dart alarm kind (tahajjud / sabah / a PrayerType name), shown nowhere —
  /// carried in the alarm metadata for the snooze Live Activity.
  final String kind;
  final String title;

  /// Ring-screen payload handed back to Dart when [openOnStop] fires.
  final String payload;

  /// Sound file name in Library/Sounds (e.g. `alarm_classic.wav`); null =
  /// the system alarm tone.
  final String? sound;

  /// Stopping the alarm opens the app's ring screen (mission alarms).
  final bool openOnStop;

  /// SF Symbol for the system stop button; null = the platform default.
  final String? stopIcon;

  /// System snooze length; null = no snooze button on the system alarm.
  final Duration? snooze;
  final String stopLabel;
  final String snoozeLabel;

  Map<String, Object?> toMap() => {
        'id': id,
        'fireEpochMs': fireTime.millisecondsSinceEpoch,
        'kind': kind,
        'title': title,
        'payload': payload,
        'sound': sound,
        'openOnStop': openOnStop,
        'stopIcon': stopIcon,
        'snoozeSeconds': snooze?.inSeconds ?? 0,
        'stopLabel': stopLabel,
        'snoozeLabel': snoozeLabel,
      };
}

/// Thin wrapper over the iOS 26 AlarmKit bridge in AppDelegate.swift.
///
/// AlarmKit alarms ring through Silent mode and Focus like the Clock app —
/// the reason this exists: the Critical Alerts entitlement that would give
/// local notifications the same power was refused by App Review. Everything
/// here is a no-op (and [isAvailable] is false) on Android and iOS < 26, so
/// callers fall back to the notification chain.
class AlarmKitService {
  AlarmKitService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.osmyildiz.digitalminaret/alarmkit';

  final MethodChannel _channel;
  bool? _supported;

  Future<bool> get isSupported async {
    if (_supported != null) return _supported!;
    if (kIsWeb || !Platform.isIOS) return _supported = false;
    try {
      _supported = await _channel.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      _supported = false;
    } on PlatformException {
      _supported = false;
    }
    return _supported!;
  }

  /// 'authorized' | 'denied' | 'notDetermined' | 'unsupported'.
  Future<String> authorizationState() async {
    if (!await isSupported) return 'unsupported';
    try {
      return await _channel.invokeMethod<String>('authorizationState') ??
          'notDetermined';
    } on PlatformException {
      return 'unsupported';
    }
  }

  /// Shows the one-time system consent sheet when not yet decided.
  Future<String> requestAuthorization() async {
    if (!await isSupported) return 'unsupported';
    try {
      return await _channel.invokeMethod<String>('requestAuthorization') ??
          'notDetermined';
    } on PlatformException {
      return 'unsupported';
    }
  }

  /// True when alarms should go through AlarmKit instead of notifications.
  Future<bool> get isAvailable async =>
      await authorizationState() == 'authorized';

  /// Schedules [alarms] (soonest first). Returns how many AlarmKit accepted.
  Future<int> schedule(List<AlarmKitAlarm> alarms) async {
    if (alarms.isEmpty || !await isSupported) return 0;
    final sorted = [...alarms]..sort((a, b) => a.fireTime.compareTo(b.fireTime));
    try {
      final res = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'schedule',
        sorted.map((a) => a.toMap()).toList(),
      );
      final error = res?['error'];
      if (error != null) debugPrint('[AlarmKit] schedule: $error');
      return (res?['scheduled'] as int?) ?? 0;
    } on PlatformException catch (e) {
      debugPrint('[AlarmKit] schedule failed: ${e.message}');
      return 0;
    }
  }

  Future<void> cancel(Iterable<int> ids) async {
    if (!await isSupported) return;
    try {
      await _channel.invokeMethod<void>('cancel', ids.toList());
    } on PlatformException catch (e) {
      debugPrint('[AlarmKit] cancel failed: ${e.message}');
    }
  }

  /// True while one of our alarms is ringing or counting down a snooze.
  Future<bool> hasActiveAlarm() async {
    if (!await isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('hasActive') ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Payload left by a stop intent that ran while Dart wasn't listening.
  Future<String?> takePendingLaunch() async {
    if (!await isSupported) return null;
    try {
      return await _channel.invokeMethod<String>('takePendingLaunch');
    } on PlatformException {
      return null;
    }
  }

  /// Live stop-intent launches while the app is running.
  void setLaunchHandler(void Function(String payload) onLaunch) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onLaunch' && call.arguments is String) {
        onLaunch(call.arguments as String);
      }
    });
  }
}
