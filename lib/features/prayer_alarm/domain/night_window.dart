/// Pure time math for the prayer-alarm module.
///
/// The Shariah night ("şer'î gece") runs from Maghrib to the *next* day's
/// Fajr. Every Tahajjud preset is expressed as a fraction of that window,
/// while the morning (Sabah/Fajr) alarm is measured backwards from Shuruq
/// (sunrise). This class owns those conversions and the legal bounds so the
/// rest of the module never re-derives the arithmetic.
///
/// All inputs are concrete [DateTime] instants produced upstream by the
/// existing AdhanService. We deliberately operate on the raw instants and
/// use microsecond-precise [Duration] arithmetic so cross-midnight nights
/// (the common case — Maghrib in the evening, Fajr after midnight) need no
/// special handling: a later instant simply has a larger value.
library;

class NightWindow {
  NightWindow({
    required this.maghrib,
    required this.fajrNext,
    required this.shuruq,
  })  : assert(
          fajrNext.isAfter(maghrib),
          'fajrNext must be after maghrib (the Shariah night spans midnight)',
        ),
        assert(
          shuruq.isAfter(fajrNext),
          'shuruq must be after fajrNext (sunrise follows dawn)',
        );

  /// Evening Maghrib — start of the Shariah night.
  final DateTime maghrib;

  /// The *next* day's Fajr — end of the Shariah night and the Tahajjud
  /// deadline.
  final DateTime fajrNext;

  /// The *next* day's Shuruq (sunrise) — the Sabah (morning) alarm deadline.
  final DateTime shuruq;

  /// Safety margin kept before Fajr for a custom Tahajjud alarm, so the user
  /// is never woken with too little time left before the night closes.
  static const Duration tahajjudGuardBeforeFajr = Duration(minutes: 15);

  /// The latest a Sabah alarm may fire before Shuruq. The morning prayer must
  /// be prayed before sunrise, so we never schedule inside the final 15
  /// minutes (matching the Tahajjud guard before Fajr).
  static const Duration sabahGuardBeforeShuruq = Duration(minutes: 15);

  /// Total length of the Shariah night (T = Fajr_next − Maghrib).
  Duration get length => fajrNext.difference(maghrib);

  /// Maghrib + T·(numerator/denominator), rounded to the nearest microsecond.
  DateTime _fractionOfNight(int numerator, int denominator) {
    final offset = (length.inMicroseconds * numerator) ~/ denominator;
    return maghrib.add(Duration(microseconds: offset));
  }

  /// Start of the last half of the night (Maghrib + T/2).
  DateTime get lastHalfStart => _fractionOfNight(1, 2);

  /// Start of the last third of the night (Maghrib + 2T/3) — the most
  /// virtuous time for Tahajjud.
  DateTime get lastThirdStart => _fractionOfNight(2, 3);

  /// Start of the last sixth of the night (Maghrib + 5T/6) — the latest
  /// reasonable rise for a short Tahajjud.
  DateTime get lastSixthStart => _fractionOfNight(5, 6);

  // --- Custom-alarm bounds -------------------------------------------------

  /// Earliest instant a custom Tahajjud alarm may be set: the start of the
  /// last half of the night.
  DateTime get tahajjudCustomEarliest => lastHalfStart;

  /// Latest instant a custom Tahajjud alarm may be set: 15 min before Fajr.
  DateTime get tahajjudCustomLatest =>
      fajrNext.subtract(tahajjudGuardBeforeFajr);

  /// Earliest instant a custom Sabah alarm may be set: Fajr itself.
  DateTime get sabahCustomEarliest => fajrNext;

  /// Latest instant any Sabah alarm (preset or custom) may fire: 20 min
  /// before Shuruq.
  DateTime get sabahLatest => shuruq.subtract(sabahGuardBeforeShuruq);

  /// Whether the custom Tahajjud window is usable. On very short summer
  /// nights the guard before Fajr can swallow the back half of the night,
  /// leaving no legal slot.
  bool get hasTahajjudCustomWindow =>
      !tahajjudCustomLatest.isBefore(tahajjudCustomEarliest);

  /// Whether the Sabah window is usable (Fajr → Shuruq−20min is non-empty).
  bool get hasSabahWindow => !sabahLatest.isBefore(sabahCustomEarliest);

  /// Clamp [candidate] into the legal custom-Tahajjud window. Returns null
  /// when no legal window exists.
  DateTime? clampTahajjudCustom(DateTime candidate) {
    if (!hasTahajjudCustomWindow) return null;
    if (candidate.isBefore(tahajjudCustomEarliest)) {
      return tahajjudCustomEarliest;
    }
    if (candidate.isAfter(tahajjudCustomLatest)) return tahajjudCustomLatest;
    return candidate;
  }

  /// Clamp [candidate] into the legal Sabah window. Returns null when no
  /// legal window exists.
  DateTime? clampSabahCustom(DateTime candidate) {
    if (!hasSabahWindow) return null;
    if (candidate.isBefore(sabahCustomEarliest)) return sabahCustomEarliest;
    if (candidate.isAfter(sabahLatest)) return sabahLatest;
    return candidate;
  }

  /// Resolve a Sabah preset given as "minutes before Shuruq". The result is
  /// never allowed past [sabahLatest]; if the requested offset would land in
  /// the 20-min guard it collapses to the guard boundary.
  DateTime sabahPresetTime(Duration beforeShuruq) {
    final requested = shuruq.subtract(beforeShuruq);
    return requested.isAfter(sabahLatest) ? sabahLatest : requested;
  }
}
