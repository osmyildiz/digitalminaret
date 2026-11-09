import 'package:digitalminaret/core/utils/qibla_bearing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Reference bearings: great-circle initial bearing to the Kaaba.
  test('New York faces north-east (~58.5 deg)', () {
    expect(qiblaBearingFromNorth(40.7128, -74.0060), closeTo(58.5, 0.5));
  });

  test('Istanbul faces south-east (~151.6 deg)', () {
    expect(qiblaBearingFromNorth(41.0082, 28.9784), closeTo(151.6, 0.5));
  });

  test('Jakarta faces west-north-west (~295 deg)', () {
    expect(qiblaBearingFromNorth(-6.2088, 106.8456), closeTo(295.1, 0.5));
  });

  test('result is always in [0, 360)', () {
    for (final lon in <double>[-179, -90, 0, 39.8, 90, 179]) {
      final b = qiblaBearingFromNorth(10, lon);
      expect(b, greaterThanOrEqualTo(0));
      expect(b, lessThan(360));
    }
  });
}
