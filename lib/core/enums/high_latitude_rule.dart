/// How Fajr and Isha are estimated at high latitudes where, in summer, the sun
/// never descends far enough below the horizon for true twilight to occur and
/// the pure-angle calculation has no solution.
///
/// [auto] picks the right rule per calculation method (Diyanet → nearestDay
/// freeze, everything else → twilightAngle), which matches what each authority
/// actually publishes. The explicit values let advanced users override.
enum HighLatitudeRule {
  /// Smart default: Diyanet → [nearestDay], all other methods → [twilightAngle].
  auto,

  /// Angle-based: Fajr/Isha placed proportionally to the (short) night using the
  /// twilight angles. Matches most aggregator tables and the Finnish reference.
  twilightAngle,

  /// One-seventh of the night before sunrise / after sunset.
  seventhOfNight,

  /// Fajr/Isha pinned to the sunset→sunrise midpoint.
  middleOfNight,

  /// "Aqrab al-ayyam" — Diyanet's nearest-valid-day freeze: during the abnormal
  /// period Fajr ≈ solar midnight and Isha is capped at one-third of the night.
  /// Reproduces official Diyanet/DİTİB European calendars.
  nearestDay,
}
