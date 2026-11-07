import 'package:flutter/foundation.dart';

/// Carries a prayer-alarm notification payload from the notification layer to
/// the app shell, which then opens the full-screen ring screen. Mirrors
/// [AdhanPlaybackBus]. The value is the raw payload string (see
/// `AlarmScheduler` / `AlarmLaunch`), or null when nothing is pending.
class AlarmLaunchBus {
  static final ValueNotifier<String?> pending = ValueNotifier<String?>(null);
}
