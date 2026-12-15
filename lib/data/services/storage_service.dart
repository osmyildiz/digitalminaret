import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/location_model.dart';
import '../models/prayer_times_model.dart';
import '../models/settings_model.dart';

class StorageService {
  StorageService({SharedPreferences? sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  final SharedPreferences? _sharedPreferences;

  Future<SharedPreferences> get _prefs async {
    return _sharedPreferences ?? SharedPreferences.getInstance();
  }

  Future<void> saveLocation(LocationModel location) async {
    final prefs = await _prefs;
    await prefs.setString(
      AppConstants.locationStorageKey,
      jsonEncode(location.toJson()),
    );
  }

  Future<LocationModel?> getLocation() async {
    final prefs = await _prefs;
    final raw = prefs.getString(AppConstants.locationStorageKey);
    if (raw == null) {
      return null;
    }
    return LocationModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(SettingsModel settings) async {
    final prefs = await _prefs;
    await prefs.setString(
      AppConstants.settingsStorageKey,
      jsonEncode(settings.toJson()),
    );
  }

  Future<SettingsModel> getSettings() async {
    final prefs = await _prefs;
    final raw = prefs.getString(AppConstants.settingsStorageKey);
    if (raw == null) {
      return SettingsModel.defaults();
    }
    return SettingsModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<bool> hasSettingsBeenSaved() async {
    final prefs = await _prefs;
    return prefs.containsKey(AppConstants.settingsStorageKey);
  }

  Future<void> savePrayerTimes(PrayerTimesModel times) async {
    final prefs = await _prefs;
    await prefs.setString(
      AppConstants.prayerTimesStorageKey,
      jsonEncode(times.toJson()),
    );
  }

  Future<PrayerTimesModel?> getPrayerTimes() async {
    final prefs = await _prefs;
    final raw = prefs.getString(AppConstants.prayerTimesStorageKey);
    if (raw == null) {
      return null;
    }
    return PrayerTimesModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<int> incrementAppOpenCount() async {
    final prefs = await _prefs;
    final current = prefs.getInt(AppConstants.appOpenCountKey) ?? 0;
    final next = current + 1;
    await prefs.setInt(AppConstants.appOpenCountKey, next);
    return next;
  }

  Future<int> getAppOpenCount() async {
    final prefs = await _prefs;
    return prefs.getInt(AppConstants.appOpenCountKey) ?? 0;
  }

  /// Records the first moment this install was seen (kept once written).
  /// Users updating from a build without this key start counting now.
  Future<DateTime> ensureFirstSeenAt(DateTime now) async {
    final prefs = await _prefs;
    final stored = prefs.getInt(AppConstants.firstSeenAtKey);
    if (stored != null) {
      return DateTime.fromMillisecondsSinceEpoch(stored);
    }
    await prefs.setInt(AppConstants.firstSeenAtKey, now.millisecondsSinceEpoch);
    return now;
  }

  Future<DateTime?> getFirstSeenAt() async {
    final prefs = await _prefs;
    final stored = prefs.getInt(AppConstants.firstSeenAtKey);
    return stored == null ? null : DateTime.fromMillisecondsSinceEpoch(stored);
  }

  /// Counts separate local calendar days on which the app was opened.
  Future<int> recordOpenDay(DateTime now) => _recordDay(
    countKey: AppConstants.openDaysCountKey,
    lastDayKey: AppConstants.lastOpenDayKey,
    now: now,
  );

  Future<int> getOpenDays() async {
    final prefs = await _prefs;
    return prefs.getInt(AppConstants.openDaysCountKey) ?? 0;
  }

  /// Counts separate local calendar days on which an alarm was dismissed
  /// from the ring screen.
  Future<int> recordAlarmWakeDay(DateTime now) => _recordDay(
    countKey: AppConstants.alarmWakeDaysCountKey,
    lastDayKey: AppConstants.lastAlarmWakeDayKey,
    now: now,
  );

  Future<int> getAlarmWakeDays() async {
    final prefs = await _prefs;
    return prefs.getInt(AppConstants.alarmWakeDaysCountKey) ?? 0;
  }

  Future<int> _recordDay({
    required String countKey,
    required String lastDayKey,
    required DateTime now,
  }) async {
    final prefs = await _prefs;
    final today = _dayKey(now);
    final count = prefs.getInt(countKey) ?? 0;
    if (prefs.getString(lastDayKey) == today) {
      return count;
    }
    await prefs.setString(lastDayKey, today);
    await prefs.setInt(countKey, count + 1);
    return count + 1;
  }

  static String _dayKey(DateTime t) {
    final local = t.toLocal();
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '${local.year}-$m-$d';
  }

  /// Moments the platform review sheet was requested. The platform decides
  /// whether it actually appears, so these are attempts, not reviews.
  Future<List<DateTime>> getReviewAttempts() async {
    final prefs = await _prefs;
    final raw = prefs.getStringList(AppConstants.reviewAttemptsKey) ?? const [];
    return raw
        .map(int.tryParse)
        .whereType<int>()
        .map(DateTime.fromMillisecondsSinceEpoch)
        .toList();
  }

  Future<void> addReviewAttempt(DateTime at) async {
    final prefs = await _prefs;
    final raw = prefs.getStringList(AppConstants.reviewAttemptsKey) ?? const [];
    await prefs.setStringList(AppConstants.reviewAttemptsKey, [
      ...raw,
      at.millisecondsSinceEpoch.toString(),
    ]);
  }

  Future<void> setLastPremiumPromptOpenCount(int value) async {
    final prefs = await _prefs;
    await prefs.setInt(AppConstants.lastPremiumPromptOpenCountKey, value);
  }

  Future<int?> getLastPremiumPromptOpenCount() async {
    final prefs = await _prefs;
    return prefs.getInt(AppConstants.lastPremiumPromptOpenCountKey);
  }

  Future<void> setLastTimezoneOffsetMinutes(int minutes) async {
    final prefs = await _prefs;
    await prefs.setInt(AppConstants.timezoneOffsetMinutesKey, minutes);
  }

  Future<int?> getLastTimezoneOffsetMinutes() async {
    final prefs = await _prefs;
    return prefs.getInt(AppConstants.timezoneOffsetMinutesKey);
  }

  Future<int> getLastSeenOnboardingVersion() async {
    final prefs = await _prefs;
    return prefs.getInt(AppConstants.lastSeenOnboardingVersionKey) ?? 0;
  }

  Future<void> setLastSeenOnboardingVersion(int version) async {
    final prefs = await _prefs;
    await prefs.setInt(AppConstants.lastSeenOnboardingVersionKey, version);
  }
}
