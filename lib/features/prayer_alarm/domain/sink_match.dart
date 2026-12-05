import 'dart:math';

/// Pure rules of the sink mission, kept free of Flutter and the platform so
/// they can be unit tested.
///
/// Photos are compared by a distance: 0 is the same picture, larger is less
/// alike. The two platforms measure it differently, so each has its own
/// [SinkScale]. Both were set on a Mac with ten unrelated scenes, each
/// cropped, shifted, rotated, blurred or darkened. Those are synthetic
/// variants, not real sink photos, so the limits are a starting point to be
/// checked on a phone with the setup screen's "Try it".

/// How many reference photos the setup asks for.
const int kSinkReferenceCount = 3;

/// Where the per-user match limit may sit for one way of comparing photos.
class SinkScale {
  const SinkScale({
    required this.min,
    required this.max,
    required this.margin,
  });

  /// Bounds of the per-user match limit.
  final double min;
  final double max;

  /// Room added on top of how far apart the user's own references are.
  final double margin;
}

/// iOS: Vision feature-print distance (revision 2). Measured 2026-11-07:
/// same scene 0.17–0.50, different scenes 0.61–1.23. The upper bound was
/// 0.65 until 2026-11-09; it now stays under the closest different pair.
const kVisionScale = SinkScale(min: 0.45, max: 0.58, margin: 0.15);

/// Android: 1 − cosine similarity of MediaPipe MobileNetV3-small
/// embeddings. Measured 2026-11-09 on the same scenes: same scene
/// 0.03–0.49 (median 0.15; 2 of 60 above 0.42), different scenes
/// 0.46–1.02. The two overlap a little, so the upper bound stays under the
/// closest different pair.
const kEmbedderScale = SinkScale(min: 0.30, max: 0.42, margin: 0.12);

/// The match limit for a set of reference photos: a little more than the
/// largest distance between any two of them (they are the same sink from
/// different angles and light), kept inside the [scale]'s bounds.
double sinkMatchLimit(
  List<double> pairwise, [
  SinkScale scale = kVisionScale,
]) {
  if (pairwise.isEmpty) return scale.min;
  final widest = pairwise.reduce(max);
  return (widest + scale.margin).clamp(scale.min, scale.max).toDouble();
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

/// The same, once the sink photo was recognized: the user is already at
/// the sink, so one round without water is enough to offer the stop
/// button (the microphone, not the user, has failed).
const int kWaterTriesAfterRecognized = 1;

/// Dry rounds after which the stop button appears.
int waterTriesBeforeDismiss({required bool recognized}) =>
    recognized ? kWaterTriesAfterRecognized : kWaterTriesBeforeDismiss;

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
