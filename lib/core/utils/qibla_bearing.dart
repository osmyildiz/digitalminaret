import 'dart:math' as math;

/// Kaaba coordinates (same reference point flutter_qiblah uses).
const double kaabaLatitude = 21.422487;
const double kaabaLongitude = 39.826206;

/// Great-circle initial bearing from ([latitude], [longitude]) to the
/// Kaaba, in degrees clockwise from true north, in [0, 360).
double qiblaBearingFromNorth(double latitude, double longitude) {
  final phi1 = _radians(latitude);
  final phi2 = _radians(kaabaLatitude);
  final deltaLambda = _radians(kaabaLongitude - longitude);
  final y = math.sin(deltaLambda) * math.cos(phi2);
  final x =
      math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);
  final degrees = math.atan2(y, x) * 180 / math.pi;
  return (degrees + 360) % 360;
}

double _radians(double degrees) => degrees * math.pi / 180;
