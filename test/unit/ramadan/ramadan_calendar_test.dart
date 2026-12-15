import 'package:digitalminaret/features/ramadan/domain/ramadan_calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Ramadan 1448 matches Diyanet: 8 Feb – 8 Mar 2027, 29 days', () {
    final r = currentOrNextRamadan(DateTime(2026, 12, 10));
    expect(r.hijriYear, 1448);
    expect(r.first, DateTime(2027, 2, 8));
    expect(r.last, DateTime(2027, 3, 8));
    expect(r.days.length, 29);
  });

  test('inside Ramadan returns the same period with day numbers', () {
    final r = currentOrNextRamadan(DateTime(2027, 2, 20, 23, 30));
    expect(r.first, DateTime(2027, 2, 8));
    expect(r.dayNumber(DateTime(2027, 2, 20, 5)), 13);
    expect(r.dayNumber(DateTime(2027, 3, 9)), isNull);
  });

  test('after Eid moves on to the next Ramadan', () {
    final r = currentOrNextRamadan(DateTime(2027, 3, 9));
    expect(r.hijriYear, 1449);
    expect(r.first, DateTime(2028, 1, 28));
  });

  test('season: from 15 Sha\'ban to the end of Ramadan', () {
    expect(isRamadanSeason(DateTime(2027, 1, 23)), isTrue); // 15 Sha'ban
    expect(isRamadanSeason(DateTime(2027, 1, 22)), isFalse); // 14 Sha'ban (Berat)
    expect(isRamadanSeason(DateTime(2027, 3, 8)), isTrue);
    expect(isRamadanSeason(DateTime(2027, 3, 9)), isFalse);
  });
}
