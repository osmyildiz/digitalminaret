import 'dart:math';

/// Pure rules of the sink mission, kept free of Flutter and the platform so
/// they can be unit tested.
///
/// Photos are compared by Vision feature-print distance (revision 2): 0 is
/// the same picture, larger is less alike. Measured on a Mac with ten
/// unrelated scenes (2026-11-07): the same scene cropped, shifted, rotated
/// or darkened gave 0.17–0.50, different scenes 0.61–1.23. Those are
/// synthetic variants, not real sink photos, so the limit below is a
/// starting point to be checked on a phone with the setup screen's "Try it".

/// How many reference photos the setup asks for.
const int kSinkReferenceCount = 3;

/// Bounds of the per-user match limit.
const double kSinkLimitMin = 0.45;
const double kSinkLimitMax = 0.65;

/// Room added on top of how far apart the user's own reference photos are.
const double kSinkLimitMargin = 0.15;

/// The match limit for a set of reference photos: a little more than the
/// largest distance between any two of them (they are the same sink from
/// different angles and light), kept inside [kSinkLimitMin, kSinkLimitMax].
double sinkMatchLimit(List<double> pairwise) {
  if (pairwise.isEmpty) return kSinkLimitMin;
  final widest = pairwise.reduce(max);
  return (widest + kSinkLimitMargin).clamp(kSinkLimitMin, kSinkLimitMax)
      .toDouble();
}

/// A photo is the user's sink when it is close enough to at least one of
/// the reference photos.
bool isSinkMatch(List<double> distances, double limit) =>
    distances.isNotEmpty && distances.reduce(min) <= limit;

/// Wrong photos after which the user may skip to the water step, so a dark
/// room or a moved camera never traps them.
const int kSinkPhotoTriesBeforeSkip = 5;

/// Water-sound score (0–1) counted as "water is running".
const double kWaterConfidence = 0.5;

/// How long water must be heard in total to stop the alarm.
const Duration kWaterNeeded = Duration(seconds: 3);

/// How long one listening round lasts before the alarm comes back.
const Duration kWaterListenWindow = Duration(seconds: 25);

/// Listening rounds without water after which a plain stop button appears.
const int kWaterTriesBeforeDismiss = 3;

/// Adds up the time running water is heard during one listening round.
///
/// The classifier reports about every 0.75 s. Each report that sounds like
/// water adds the time since the previous report (at most one second, so a
/// stall can't count as water); reports below [kWaterConfidence] add nothing
/// but don't reset what was heard, since a faucet briefly drowned out by a
/// cough is still running.
class WaterTracker {
  DateTime? _last;
  Duration _heard = Duration.zero;

  Duration get heard => _heard;
  bool get isDone => _heard >= kWaterNeeded;
  double get progress =>
      (_heard.inMilliseconds / kWaterNeeded.inMilliseconds).clamp(0, 1)
          .toDouble();

  /// Register one classifier report; returns true once enough water has
  /// been heard.
  bool add(double confidence, DateTime now) {
    final last = _last;
    _last = now;
    if (isDone) return true;
    if (confidence >= kWaterConfidence && last != null) {
      var gap = now.difference(last);
      if (gap > const Duration(seconds: 1)) gap = const Duration(seconds: 1);
      if (!gap.isNegative) _heard += gap;
    }
    return isDone;
  }
}
