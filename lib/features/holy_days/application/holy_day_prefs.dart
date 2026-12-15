import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/date_key.dart';

/// The holy-day greeting is shown once per day: the key of the day it was
/// last shown on is stored on the device.
class HolyDaySplashStore {
  const HolyDaySplashStore();
  static const _key = 'holy_day.splash_shown';

  Future<bool> shownOn(DateTime day) async =>
      (await SharedPreferences.getInstance()).getString(_key) == dateKey(day);

  Future<void> markShown(DateTime day) async =>
      (await SharedPreferences.getInstance()).setString(_key, dateKey(day));
}
