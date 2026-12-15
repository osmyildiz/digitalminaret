import 'package:digitalminaret/features/holy_days/domain/holy_days.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Kadir 1448: the evening of 2027-03-05 (26 Ramadan).
  test('quiet before the last ten nights', () {
    expect(kadirReminder(DateTime(2027, 2, 26, 12)), isNull);
  });

  test('counts down through the last ten nights', () {
    expect(kadirReminder(DateTime(2027, 2, 27, 12))!.daysLeft, 6);
    expect(kadirReminder(DateTime(2027, 3, 4, 23))!.daysLeft, 1);
  });

  test('is "tonight" on the day and until fajr after midnight', () {
    expect(kadirReminder(DateTime(2027, 3, 5, 9))!.daysLeft, 0);
    final fajr = DateTime(2027, 3, 6, 5, 50);
    expect(
      kadirReminder(DateTime(2027, 3, 6, 3), fajrToday: fajr)!.daysLeft,
      0,
    );
    expect(kadirReminder(DateTime(2027, 3, 6, 7), fajrToday: fajr), isNull);
  });

  test('next year uses that year’s date', () {
    expect(kadirReminder(DateTime(2028, 2, 20, 12))!.day.date,
        DateTime(2028, 2, 22));
  });
}
