import '../../../core/rules/season_rules_service.dart';

/// One Ramadan: its Hijri year and every Gregorian day of the fast, in
/// order (29 or 30). Day numbers follow the app's Hijri calendar (Umm
/// al-Qura), which matches Diyanet's announced dates.
class RamadanPeriod {
  const RamadanPeriod({required this.hijriYear, required this.days});

  final int hijriYear;
  final List<DateTime> days;

  DateTime get first => days.first;
  DateTime get last => days.last;

  /// 1-based day of Ramadan for [date], or null outside this Ramadan.
  int? dayNumber(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final i = days.indexWhere((x) => x == d);
    return i < 0 ? null : i + 1;
  }

  bool contains(DateTime date) => dayNumber(date) != null;
}

/// The Ramadan that [now] is in, or else the next one to come.
RamadanPeriod currentOrNextRamadan(
  DateTime now, {
  SeasonRulesService rules = const DefaultSeasonRulesService(),
}) {
  var d = DateTime(now.year, now.month, now.day);
  // Walk back to the first day when we are inside Ramadan…
  if (rules.isRamadan(d)) {
    while (rules.isRamadan(d.subtract(const Duration(days: 1)))) {
      d = d.subtract(const Duration(days: 1));
    }
  } else {
    // …or forward to the next first day (at most one Hijri year away).
    var guard = 0;
    while (!rules.isRamadan(d) && guard++ < 400) {
      d = DateTime(d.year, d.month, d.day + 1);
    }
  }
  final year = rules.toHijri(d).year;
  final days = <DateTime>[];
  while (rules.isRamadan(d)) {
    days.add(d);
    d = DateTime(d.year, d.month, d.day + 1);
  }
  return RamadanPeriod(hijriYear: year, days: days);
}

/// Whether Home's Ramadan shortcut should pulse for attention: through the
/// three holy months (Rajab, Sha'ban, Ramadan).
bool isThreeMonths(
  DateTime now, {
  SeasonRulesService rules = const DefaultSeasonRulesService(),
}) {
  final m = rules.toHijri(now).month;
  return m >= 7 && m <= 9;
}

/// Mid-Sha'ban (when people start preparing) to the last day of Ramadan.
bool isRamadanSeason(
  DateTime now, {
  SeasonRulesService rules = const DefaultSeasonRulesService(),
}) {
  final h = rules.toHijri(now);
  return h.month == 9 || (h.month == 8 && h.day >= 15);
}
