import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:workmanager/workmanager.dart';

import 'app.dart';
import 'background/background_tasks.dart';
import 'core/utils/logger.dart';
import 'data/services/premium_service.dart';
import 'data/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz_data.initializeTimeZones();
  // Load locale date symbols so DateFormat can render month/day names in the
  // user's selected language (otherwise it silently falls back to en_US).
  await initializeDateFormatting();

  final supportsWorkmanager =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  if (supportsWorkmanager) {
    await Workmanager().initialize(callbackDispatcher);
    try {
      await Workmanager().registerPeriodicTask(
        dailyPrayerUpdateTask,
        dailyPrayerUpdateTask,
        frequency: const Duration(hours: 24),
        initialDelay: const Duration(minutes: 15),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(networkType: NetworkType.notRequired),
      );
    } catch (error) {
      AppLogger.debug('Workmanager register failed: $error');
    }
  }
  // Dev-only escape hatch: `--dart-define=SKIP_NOTIF=true` skips the
  // notification bootstrap (and its permission prompt, which blocks the first
  // frame) so simulator preview runs can reach the UI unattended.
  const skipNotificationBootstrap = bool.fromEnvironment('SKIP_NOTIF');
  if (!skipNotificationBootstrap) {
    try {
      // Must be ready before first frame so notification-tap payload is not missed.
      await NotificationService().initialize();
    } catch (error) {
      AppLogger.debug('Notification bootstrap failed: $error');
    }
  }

  runApp(const DigitalMinaretApp());

  // Keep RevenueCat async to avoid slowing startup.
  Future<void>(() async {
    try {
      await PremiumService().initialize();
    } catch (error) {
      AppLogger.debug('Premium bootstrap failed: $error');
    }
  });
}
