// Guards the embedded Umm al-Qura table against the known-correct dates that
// Diyanet / Saudi / Google / Apple agree on (the bug was the old arithmetic
// tabular calendar being ~1 day off).
import 'package:digitalminaret/core/rules/umm_al_qura.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void check(int gy, int gm, int gd, int hy, int hm, int hday) {
    final h = ummAlQuraFromGregorian(gy, gm, gd);
    expect(h, isNotNull, reason: '$gy-$gm-$gd should be in range');
    expect(h!.year, hy);
    expect(h.month, hm);
    expect(h.day, hday);
  }

  test('the reported bug: 26 Jun 2026 is 11 Muharram 1448 (not 10)', () {
    check(2026, 6, 26, 1448, 1, 11);
  });

  test('1 Ramadan 1447 = 18 Feb 2026', () => check(2026, 2, 18, 1447, 9, 1));
  test('1 Ramadan 1446 = 1 Mar 2025', () => check(2025, 3, 1, 1446, 9, 1));
  test('Arafah 1448 (9 Dhul-Hijjah) = 15 May 2027',
      () => check(2027, 5, 15, 1448, 12, 9));

  test('returns null outside the embedded table range', () {
    expect(ummAlQuraFromGregorian(1800, 1, 1), isNull);
    expect(ummAlQuraFromGregorian(2200, 1, 1), isNull);
  });
}
